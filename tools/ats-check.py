#!/usr/bin/env python3
"""Check how applicant tracking systems (ATS) will read your CV or letter.

An ATS does not look at your PDF; it reads the text layer. This script reads
that text layer with up to three independent PDF text extractors, the same
kind of libraries that resume parsers are built on, and checks for the
problems that make a parser misread a CV:

  * no text layer, or text that comes out as junk (icon-font characters,
    "(cid:12)" codes, ligature characters such as "ﬁ");
  * name, e-mail address and phone number not found near the top;
  * words split by wide letter spacing ("E X P E R I E N C E");
  * extractors disagreeing about the reading order (a sign of columns);
  * missing PDF metadata (title, author, language);
  * missing standard section headings.

Optionally it compares your CV with a vacancy and lists which of its terms
you do not mention (--job), or checks a list of must-have keywords
(--keywords).

Usage:
    python tools/ats-check.py build/cv-en.pdf
    python tools/ats-check.py build/cv-en.pdf --job vacancy.txt
    python tools/ats-check.py build/*.pdf --write-text build/text

Extractors used when installed (at least one is needed):
    pdftotext   (poppler-utils; ships with TeX Live on Windows)
    pdfminer    (pip install pdfminer.six)
    PyMuPDF     (pip install pymupdf)

Exit status: 0 when all checks pass, 1 when a check fails (warnings do not
fail unless --strict is given), 2 when no extractor is available.

A clean result means the text layer is sound. It cannot promise how a
specific vendor's parser maps that text onto its fields; no tool can.
"""

from __future__ import annotations

import argparse
import difflib
import re
import shutil
import subprocess
import sys
import unicodedata
from collections import Counter
from pathlib import Path

if hasattr(sys.stdout, "reconfigure"):
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except Exception:  # pragma: no cover
        pass

# --------------------------------------------------------------- extractors --


def extract_pdftotext(pdf: Path) -> str | None:
    exe = shutil.which("pdftotext")
    if not exe:
        return None
    res = subprocess.run([exe, "-enc", "UTF-8", str(pdf), "-"],
                         capture_output=True)
    if res.returncode != 0:
        return None
    return res.stdout.decode("utf-8", errors="replace")


def extract_pdfminer(pdf: Path) -> str | None:
    try:
        from pdfminer.high_level import extract_text
    except ImportError:
        return None
    return extract_text(str(pdf))


def extract_pymupdf(pdf: Path) -> str | None:
    try:
        import fitz  # PyMuPDF
    except ImportError:
        try:
            import pymupdf as fitz  # newer package name
        except ImportError:
            return None
    with fitz.open(str(pdf)) as doc:
        return "\n".join(page.get_text() for page in doc)


EXTRACTORS = {
    "pdftotext": extract_pdftotext,
    "pdfminer": extract_pdfminer,
    "pymupdf": extract_pymupdf,
}


def read_metadata(pdf: Path) -> dict[str, str]:
    """Title/Author/Subject/Keywords/Lang, from whichever library is present."""
    meta: dict[str, str] = {}
    try:
        import fitz
        with fitz.open(str(pdf)) as doc:
            for k in ("title", "author", "subject", "keywords"):
                if doc.metadata.get(k):
                    meta[k] = doc.metadata[k]
            kind, val = doc.xref_get_key(doc.pdf_catalog(), "Lang")
            if kind != "null":
                meta["lang"] = val.strip("()")
        return meta
    except Exception:
        pass
    exe = shutil.which("pdfinfo")
    if exe:
        res = subprocess.run([exe, "-enc", "UTF-8", str(pdf)], capture_output=True)
        for line in res.stdout.decode("utf-8", errors="replace").splitlines():
            key, _, val = line.partition(":")
            if key.lower() in ("title", "author", "subject", "keywords") and val.strip():
                meta[key.lower()] = val.strip()
    return meta


# ------------------------------------------------------------------ checks --

HEADINGS = {
    # canonical -> accepted spellings (en, nl, fr, de)
    "experience": ["experience", "work experience", "professional experience",
                   "employment", "werkervaring", "ervaring", "beroepservaring",
                   "expérience", "expérience professionnelle", "berufserfahrung"],
    "education": ["education", "opleiding", "opleidingen", "formation",
                  "ausbildung", "studies"],
    "skills": ["skills", "technical skills", "vaardigheden", "competenties",
               "compétences", "kenntnisse", "fähigkeiten"],
    "languages": ["languages", "talen", "talenkennis", "langues", "sprachen"],
    "projects": ["projects", "projecten", "projets", "projekte"],
    "certificates": ["certificates", "certifications", "certificaten",
                     "certificats", "zertifikate"],
    "publications": ["publications", "publicaties", "publikationen"],
    "volunteering": ["volunteering", "volunteer work", "vrijwilligerswerk",
                     "bénévolat", "ehrenamt"],
    "interests": ["interests", "hobbies", "interesses", "centres d'intérêt",
                  "hobby's", "interessen"],
    "summary": ["summary", "profile", "profiel", "about me", "over mij",
                "samenvatting", "profil"],
}

EMAIL_RE = re.compile(r"[\w.+-]+@[\w-]+(?:\.[\w-]+)+")
PHONE_RE = re.compile(r"(?:\+|00)\d{1,3}[\s./-]?(?:\(0\)[\s./-]?)?\d(?:[\s./-]?\d){6,12}"
                      r"|\b0\d(?:[\s./-]?\d){7,9}\b")
MONTHS = (r"jan|feb|mar|mrt|apr|may|mei|jun|jul|aug|sep|sept|oct|okt|nov|dec|"
          r"january|february|march|april|june|july|august|september|october|"
          r"november|december|januari|februari|maart|juni|juli|augustus|"
          r"oktober")
DATE_RANGE_RE = re.compile(
    rf"(?:(?:{MONTHS})\.?\s+)?(?:19|20)\d\d\s*[–—-]\s*"
    rf"(?:(?:(?:{MONTHS})\.?\s+)?(?:19|20)\d\d|present|now|current|heden|nu|"
    rf"aujourd'hui|heute)", re.IGNORECASE)
SPACED_RE = re.compile(r"(?<!\S)(?:[A-Za-zÀ-ÿ] ){4,}[A-Za-zÀ-ÿ](?!\S)")
CID_RE = re.compile(r"\(cid:\d+\)")

STOPWORDS = set("""
a about above after again against all also am an and any are as at be because
been before being below between both but by can could did do does doing down
during each few for from further had has have having he her here hers him his
how i if in into is it its itself just me more most my no nor not now of off
on once only or other our ours out over own same she should so some such than
that the their them then there these they this those through to too under
until up very was we were what when where which while who whom why will with
would you your yours able across ability etc e.g. i.e. strong good excellent
within role team work working join looking you'll we're who're new well
de het een en van in op te dat die voor met is zijn er aan als bij ook om tot
uit over naar door je jij jouw u uw we wij ons onze hun ze zij hij haar zich
of maar dan niet wel nog meer heel zeer geen kan kunnen moet moeten wordt
worden werd heeft hebben had was waren deze dit wat wie waar hoe binnen
functie profiel taken aanbod bedrijf team kandidaat sterke goede ervaring
""".split())


class Report:
    def __init__(self, ascii_only: bool) -> None:
        self.fails = 0
        self.warns = 0
        self.ok_mark, self.warn_mark, self.fail_mark, self.info_mark = (
            ("[ok]", "[!!]", "[XX]", "[..]") if ascii_only else ("✔", "!", "✘", "·"))

    def ok(self, msg: str) -> None:
        print(f"  {self.ok_mark} {msg}")

    def warn(self, msg: str) -> None:
        self.warns += 1
        print(f"  {self.warn_mark} {msg}")

    def fail(self, msg: str) -> None:
        self.fails += 1
        print(f"  {self.fail_mark} {msg}")

    def info(self, msg: str) -> None:
        print(f"  {self.info_mark} {msg}")


def norm(text: str) -> str:
    text = unicodedata.normalize("NFKC", text)
    return re.sub(r"\s+", " ", text).strip().lower()


def words(text: str) -> list[str]:
    return re.findall(r"[\w@.+-]+", norm(text))


def heading_lines(text: str) -> list[str]:
    found = []
    lines = [norm(l) for l in text.splitlines()]
    for canon, variants in HEADINGS.items():
        if any(l in variants for l in lines):
            found.append(canon)
    return found


def junk_chars(text: str) -> Counter:
    bad: Counter = Counter()
    for ch in text:
        cp = ord(ch)
        if 0xE000 <= cp <= 0xF8FF:
            bad[f"U+{cp:04X} (icon-font / private use)"] += 1
        elif cp == 0xFFFD:
            bad["U+FFFD (unknown character)"] += 1
        elif 0xFB00 <= cp <= 0xFB06:
            bad[f"U+{cp:04X} ligature '{ch}'"] += 1
        elif cp < 32 and ch not in "\n\r\t\f":
            bad[f"U+{cp:04X} (control character)"] += 1
    for m in CID_RE.findall(text):
        bad["(cid:N) unmapped glyph"] += 1
    return bad


JOB_NOISE = set("""
develop develops developing connect connects carry prepare prepares support
supports specify bring brings final least degree vacancy fictional example ref
looking join across will what you your our offer offers apply plus asset
including include includes such various ensure experience years year knowledge
fluent master master's bachelor based must required preferred skills work
""".split())


def _technical(tok: str) -> bool:
    return (any(c.isdigit() for c in tok) or any(c.isupper() for c in tok[1:])
            or (tok.isupper() and len(tok) >= 2) or "/" in tok)


def job_terms(job_text: str) -> list[str]:
    """Rank vacancy terms: technical terms, then word pairs, then frequent words."""
    # word pairs never cross a line break or punctuation
    fragments = re.split(r"[\n,;:()]|\.\s", job_text)
    toks: list[str] = []
    for frag in fragments:
        raw = re.findall(r"[A-Za-zÀ-ÿ][A-Za-zÀ-ÿ0-9+#./'-]*[A-Za-z0-9+#]", frag)
        toks += [t.strip(".-/'") for t in raw] + ["|"]

    def content(t: str) -> bool:
        low = t.lower()
        if t == "|":
            return False
        return len(low) >= 3 and low not in STOPWORDS and low not in JOB_NOISE

    def ident(t: str) -> bool:  # reference numbers such as PSE-2026-14
        return bool(re.search(r"\d{4}", t)) and "-" in t

    tech: Counter = Counter()
    pairs: Counter = Counter()
    words_: Counter = Counter()
    for i, t in enumerate(toks):
        if not content(t) or ident(t):
            continue
        if _technical(t):
            tech[t] += 1
        else:
            words_[t.lower()] += 1
        if i + 1 < len(toks) and content(toks[i + 1]) and not ident(toks[i + 1]):
            pairs[f"{t} {toks[i + 1]}"] += 1
    for m in re.findall(r"\b(?:IEC|ISO|EN|IEEE|NEN|DIN)\s?\d{3,5}(?:-\d+)*", job_text):
        tech[m] += 2
    ranked = [t for t, _ in tech.most_common()]
    ranked += [p for p, _ in pairs.most_common(25)]
    ranked += [w for w, n in words_.most_common() if n >= 2]
    seen, out = set(), []
    for t in ranked:
        if t.lower() not in seen:
            seen.add(t.lower())
            out.append(t)
    return out


# -------------------------------------------------------------------- main --


def check_pdf(pdf: Path, args, rep: Report) -> None:
    print(f"\n{pdf}")
    texts: dict[str, str] = {}
    for name, fn in EXTRACTORS.items():
        try:
            out = fn(pdf)
        except Exception as exc:  # a broken PDF is itself a finding
            rep.fail(f"{name} could not read the file: {exc}")
            continue
        if out is not None:
            texts[name] = out
    if not texts:
        print("  No extractor available. Install poppler-utils, pdfminer.six or pymupdf.")
        sys.exit(2)
    rep.info("extractors: " + ", ".join(texts))

    if args.write_text:
        out_dir = Path(args.write_text)
        out_dir.mkdir(parents=True, exist_ok=True)
        for name, text in texts.items():
            (out_dir / f"{pdf.stem}.{name}.txt").write_text(text, encoding="utf-8")
        rep.info(f"extracted text written to {out_dir}")

    primary_name = next(iter(texts))
    primary = texts[primary_name]

    # 1. text layer
    for name, text in texts.items():
        n = len(norm(text))
        if n < 200:
            rep.fail(f"{name}: almost no text ({n} characters). Is the PDF a scan or image?")
    if all(len(norm(t)) >= 200 for t in texts.values()):
        rep.ok(f"text layer present ({len(norm(primary))} characters)")

    # 2. junk characters
    any_junk = False
    for name, text in texts.items():
        bad = junk_chars(text)
        if bad:
            any_junk = True
            detail = ", ".join(f"{k} ×{v}" for k, v in bad.most_common(4))
            rep.fail(f"{name}: unreadable characters: {detail}")
    if not any_junk:
        rep.ok("no junk characters (icon glyphs, ligatures, unmapped glyphs)")

    # 3. spaced-out letters
    spaced = SPACED_RE.findall(primary)
    if spaced:
        rep.warn("letters split by wide spacing: " + "; ".join(s.strip() for s in spaced[:3]))
    else:
        rep.ok("no words torn apart by letter spacing")

    # 4. metadata
    meta = read_metadata(pdf)
    missing = [k for k in ("title", "author") if not meta.get(k)]
    if missing:
        rep.warn("PDF metadata missing: " + ", ".join(missing))
    else:
        rep.ok(f"metadata: title \"{meta['title']}\", author \"{meta['author']}\""
               + (f", language {meta['lang']}" if meta.get("lang") else ""))

    # 5. identity and contact details near the top
    head = norm(primary[:600])
    author = norm(meta.get("author", ""))
    if author:
        if all(author in norm(t[:600]) for t in texts.values()):
            rep.ok(f"name \"{meta['author']}\" found at the top by every extractor")
        else:
            rep.fail(f"name \"{meta['author']}\" not found at the top of the text")
    emails = EMAIL_RE.findall(primary)
    if emails and emails[0].lower() in head:
        rep.ok(f"e-mail address found: {emails[0]}")
    elif emails:
        rep.warn(f"e-mail address {emails[0]} found, but not near the top")
    else:
        rep.fail("no e-mail address found in the text")
    phones = PHONE_RE.findall(primary)
    if phones:
        rep.ok(f"phone number found: {phones[0].strip()}")
    else:
        rep.warn("no phone number found (use an international format, e.g. +32 470 12 34 56)")

    # 6. reading order agreement
    if len(texts) > 1:
        base = words(primary)
        for name, text in texts.items():
            if name == primary_name:
                continue
            ratio = difflib.SequenceMatcher(None, base, words(text), autojunk=False).ratio()
            if ratio < 0.90:
                rep.warn(f"reading order differs between {primary_name} and {name} "
                         f"({ratio:.0%} agreement); columns or floating boxes?")
            else:
                rep.ok(f"{primary_name} and {name} agree on the reading order ({ratio:.0%})")

    # 7. sections and dates (CVs only)
    found = heading_lines(primary)
    is_cv = len(found) >= 2
    if is_cv:
        rep.ok("section headings recognised: " + ", ".join(found))
        for must in ("experience", "education"):
            if must not in found:
                rep.warn(f"no standard '{must}' heading; parsers look for the usual names")
        dates = DATE_RANGE_RE.findall(primary)
        rep.info(f"{len(dates)} date ranges recognised, e.g. " + "; ".join(dates[:3]))
    else:
        rep.info("fewer than two standard section headings: treated as a letter")

    # 8. keywords
    corpus = norm(" ".join(texts.values()))
    if args.keywords:
        kws = [k.strip() for k in Path(args.keywords).read_text(encoding="utf-8").splitlines()
               if k.strip() and not k.startswith("#")]
        hit = [k for k in kws if norm(k) in corpus]
        miss = [k for k in kws if norm(k) not in corpus]
        rep.info(f"keywords: {len(hit)}/{len(kws)} found")
        if miss:
            rep.warn("missing keywords: " + ", ".join(miss))
    if args.job:
        top = job_terms(Path(args.job).read_text(encoding="utf-8"))[:50]
        hit = [t for t in top if norm(t) in corpus]
        miss = [t for t in top if norm(t) not in corpus]
        rep.info(f"vacancy terms covered: {len(hit)} of {len(top)} "
                 "(technical terms and word pairs first)")
        if hit:
            rep.info("found: " + ", ".join(hit[:20]))
        if miss:
            rep.info("not in your text (add only what is true for you): "
                     + ", ".join(miss[:20]))


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("pdf", nargs="+", type=Path)
    ap.add_argument("--job", help="text file with the vacancy, to compare terms")
    ap.add_argument("--keywords", help="text file with one must-have keyword per line")
    ap.add_argument("--write-text", metavar="DIR",
                    help="save each extractor's output as text files in DIR")
    ap.add_argument("--strict", action="store_true", help="treat warnings as failures")
    ap.add_argument("--ascii", action="store_true", help="plain ASCII markers")
    args = ap.parse_args()

    rep = Report(args.ascii)
    for pdf in args.pdf:
        if not pdf.exists():
            rep.fail(f"{pdf} does not exist")
            continue
        check_pdf(pdf, args, rep)

    print(f"\n{rep.fails} failed, {rep.warns} warnings")
    sys.exit(1 if rep.fails or (args.strict and rep.warns) else 0)


if __name__ == "__main__":
    main()
