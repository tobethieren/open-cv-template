#!/usr/bin/env python3
"""Check the content of your CV: what a recruiter notices and a PDF check cannot.

ats-check.py tells you whether software can read your PDF. This script reads
your .tex sources (following \\input) and points out the things that make a
person stop reading, each backed by a source in docs/cv-guide.md:

  * bullets that open weakly ("Responsible for", "Helped",
    "Verantwoordelijk voor") or with "I";
  * bullets without a number, and bullets that run past about two lines;
  * entries with more than six bullets, and a summary longer than five lines;
  * claims a reader cannot check ("team player", "gedreven", "motivated");
  * personal data that is not needed, or not usual where you apply
    (marital status, ID numbers, date of birth, nationality);
  * "references available on request";
  * mixed date styles ("Mar 2023" next to "03/2023") and repeated words.

It does not check spelling. Run a spell checker as well (LanguageTool, or the
one in your editor): in an experiment with 445 Belgian recruiters, a CV with
a few spelling errors was 7 percentage points less likely to be invited.

Usage:
    python tools/cv-lint.py src/en/cv.tex
    python tools/cv-lint.py src/nl/cv.tex --all

Everything it reports is advice, not an error. The exit status is 0, or 1
with --strict when there is advice.
"""

from __future__ import annotations

import argparse
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path

if hasattr(sys.stdout, "reconfigure"):
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except Exception:  # pragma: no cover
        pass

# ------------------------------------------------------------- word lists --
# Openings that describe a duty instead of an achievement (Boston University, MIT).
WEAK_OPENINGS = [
    # English
    "responsible for", "responsibilities included", "duties included",
    "duties:", "tasks:", "tasked with", "in charge of", "helped", "assisted",
    "worked on", "worked with", "worked as", "involved in", "participated in",
    "was part of", "took part in", "supported",
    # Dutch
    "verantwoordelijk voor", "taken:", "takenpakket", "instaan voor",
    "stond in voor", "hielp", "hielp mee", "meegeholpen", "meegewerkt",
    "werkte mee", "werkte aan", "betrokken bij", "deelgenomen aan",
    "nam deel aan", "ondersteunde", "ondersteuning bij",
]

# Self-descriptions a reader cannot check. VDAB: back a quality up with an
# example ("customer-oriented: three years in a call centre") or leave it out.
CLAIMS = [
    # English
    "team player", "hard-working", "hardworking", "highly motivated",
    "self-motivated", "motivated", "passionate", "results-driven",
    "result-oriented", "results-oriented", "detail-oriented", "go-getter",
    "self-starter", "dynamic", "think outside the box", "synergy",
    "excellent communication skills", "strong communication skills",
    "good communication skills", "fast learner", "quick learner",
    "eager to learn", "proactive", "stress-resistant", "perfectionist",
    "people person", "can-do",
    # Dutch
    "teamspeler", "teamplayer", "gemotiveerd", "gedreven", "gepassioneerd",
    "leergierig", "stressbestendig", "resultaatgericht", "flexibel",
    "dynamisch", "communicatief sterk", "communicatieve vaardigheden",
    "proactief", "perfectionist", "punctueel", "zelfstandig werken",
    "sociaal vaardig", "oplossingsgericht", "klantvriendelijk",
]

NUMBER_WORDS = (
    r"one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|"
    r"twenty|thirty|hundred|thousand|million|half|halved|doubled|tripled|"
    r"twice|dozen|een|twee|drie|vier|vijf|zes|zeven|acht|negen|tien|elf|"
    r"twaalf|twintig|dertig|honderd|duizend|miljoen|helft|halve|halveerde|"
    r"verdubbelde|verdrievoudigde|dubbel"
)

MONTHS = (
    r"jan|feb|mar|apr|may|jun|jul|aug|sep|sept|oct|nov|dec|"
    r"mrt|mei|okt|maart|januari|februari|april|juni|juli|augustus|"
    r"september|oktober|november|december|january|february|march|june|"
    r"july|august|october"
)

# (pattern, message, severity) for personal data
PERSONAL = [
    (r"\b(marital status|married|unmarried|divorced|burgerlijke staat|"
     r"gehuwd|ongehuwd|getrouwd|samenwonend|wettelijk samenwonend)\b",
     "marital status: leave it out; it is not relevant and invites bias", "warn"),
    (r"\b(rijksregisternummer|national register number|national insurance number|"
     r"social security number|burgerservicenummer|bsn)\b|\b\d{2}\.\d{2}\.\d{2}-\d{3}\.\d{2}\b",
     "an ID number: never put it on a CV", "warn"),
    (r"\b(date of birth|born on|born in \d{4}|geboren op|geboortedatum)\b",
     "date of birth: expected in Germany, Austria and Switzerland, optional in "
     "Belgium and the Netherlands, left out in the UK and Ireland", "info"),
    (r"\b(nationality|nationaliteit)\b",
     "nationality: only needed when you need a work permit or the employer asks", "info"),
]

REFERENCES = re.compile(
    r"references? (are )?(available )?(up)?on request|references available|"
    r"referenties (zijn )?(beschikbaar )?op (aan)?vraag|referenties beschikbaar",
    re.I)

# ------------------------------------------------------------ TeX reading --


def strip_comments(text: str) -> str:
    return re.sub(r"(?<!\\)%.*", "", text)


def read_tex(path: Path, seen: set[Path] | None = None) -> str:
    """Return the source with every \\input / \\include inlined."""
    seen = seen or set()
    path = path.resolve()
    if path in seen or not path.exists():
        return ""
    seen.add(path)
    text = strip_comments(path.read_text(encoding="utf-8"))
    text = re.sub(r"\\documentclass(\[[^\]]*\])?\{[^}]*\}", "", text)

    def inline(m: re.Match) -> str:
        name = m.group(2).strip()
        target = (path.parent / name)
        if target.suffix != ".tex":
            target = target.with_name(target.name + ".tex")
        if not target.exists():
            return ""
        return read_tex(target, seen)

    return re.sub(r"\\(input|include)\{([^}]*)\}", inline, text)


def brace_arg(text: str, pos: int) -> tuple[str, int] | None:
    """Read one {...} group starting at or after pos (skipping spaces)."""
    while pos < len(text) and text[pos] in " \t\n":
        pos += 1
    if pos >= len(text) or text[pos] != "{":
        return None
    depth = 0
    for i in range(pos, len(text)):
        c = text[i]
        if c == "\\":
            continue
        if c == "{" and (i == 0 or text[i - 1] != "\\"):
            depth += 1
        elif c == "}" and text[i - 1] != "\\":
            depth -= 1
            if depth == 0:
                return text[pos + 1:i], i + 1
    return None


def command_args(text: str, names: list[str], count: int) -> list[list[str]]:
    """All occurrences of \\name{..}{..}... with `count` brace arguments."""
    out = []
    pattern = re.compile(r"\\(" + "|".join(map(re.escape, names)) + r")(?![A-Za-z])(\[[^\]]*\])?")
    for m in pattern.finditer(text):
        pos, args = m.end(), []
        for _ in range(count):
            got = brace_arg(text, pos)
            if got is None:
                break
            arg, pos = got
            args.append(arg)
        if len(args) == count:
            out.append(args)
    return out


def plain(tex: str) -> str:
    """Rough TeX-to-text, good enough for word checks."""
    s = tex
    s = s.replace("\\,", " ").replace("~", " ").replace("--", "–")
    s = s.replace("\\%", "%").replace("\\&", "&").replace("\\_", "_")
    s = s.replace("``", '"').replace("''", '"')
    s = re.sub(r"\\textperiodcentered(\{\})?", "·", s)
    s = re.sub(r"\\href\{[^}]*\}", "", s)
    s = re.sub(r"\\(begin|end)\{[^}]*\}", " ", s)
    s = re.sub(r"\\[A-Za-z@]+\*?(\[[^\]]*\])?", "", s)
    s = s.replace("{", "").replace("}", "").replace("\\", "")
    return re.sub(r"\s+", " ", s).strip()


def plain_marked(tex: str) -> str:
    """Like plain(), but a command or line break leaves a boundary mark, so
    that words from two different fields never look like a repeat."""
    s = re.sub(r"\\\\|\\par\b|\n\s*\n", " \u00a6 ", tex)
    s = re.sub(r"\\[A-Za-z@]+\*?", " \u00a6 ", s)
    return plain(s)


def bullets(desc: str) -> list[str]:
    parts = re.split(r"\\item(?![A-Za-z])", desc)
    return [plain(p) for p in parts[1:] if plain(p)]

# ---------------------------------------------------------------- report --


@dataclass
class Report:
    ascii_only: bool
    advice: int = 0
    lines: list[str] = field(default_factory=list)

    def mark(self, kind: str) -> str:
        if self.ascii_only:
            return {"ok": "[ok]", "warn": "[!!]", "info": "[..]"}[kind]
        return {"ok": "✔", "warn": "!", "info": "·"}[kind]

    def ok(self, msg: str) -> None:
        print(f"  {self.mark('ok')} {msg}")

    def warn(self, msg: str, details: list[str] | None = None) -> None:
        self.advice += 1
        print(f"  {self.mark('warn')} {msg}")
        for d in details or []:
            print(f"      {d}")

    def info(self, msg: str) -> None:
        print(f"  {self.mark('info')} {msg}")


def short(s: str, n: int = 90) -> str:
    return s if len(s) <= n else s[: n - 1] + "…"


def lint(path: Path, rep: Report, show_all: bool) -> None:
    print(f"\n{path}")
    src = read_tex(path)
    if not src:
        rep.warn("file not found or empty")
        return
    limit = None if show_all else 5

    entries = command_args(src, ["cventry", "cvblok"], 6)
    summaries = command_args(src, ["cvsummary", "cvsamenvatting"], 1)
    all_bullets: list[str] = []
    for e in entries:
        items = bullets(e[4])
        all_bullets += items
        if len(items) > 6:
            rep.warn(f"{plain(e[1])}: {len(items)} bullets; three to five is "
                     "easier to scan, fewer for older roles")

    # --- bullet openings
    weak = []
    for b in all_bullets:
        low = b.lower()
        for w in WEAK_OPENINGS:
            if low.startswith(w):
                weak.append(f'"{short(b)}"')
                break
    if not all_bullets:
        pass
    elif weak:
        rep.warn(f"{len(weak)} bullet(s) open with a duty, not an action "
                 "(start with a verb such as designed, built, cut, led):",
                 weak[:limit])
    else:
        rep.ok("bullets open with an action verb, not a duty")

    pron = [f'"{short(b)}"' for b in all_bullets if re.match(r"(I|Ik)\b", b)]
    if pron:
        rep.warn("bullets that start with I / Ik; drop the pronoun:", pron[:limit])

    # --- numbers
    if all_bullets:
        numre = re.compile(r"\d|\b(" + NUMBER_WORDS + r")\b", re.I)
        without = [b for b in all_bullets if not numre.search(b)]
        share = 1 - len(without) / len(all_bullets)
        msg = (f"{len(all_bullets) - len(without)} of {len(all_bullets)} bullets "
               f"contain a number ({share:.0%})")
        if share < 0.5:
            rep.warn(msg + "; add size, count, time or money saved where you can:",
                     [f'"{short(b)}"' for b in without][:limit])
        else:
            rep.ok(msg)

        long_ = [f'"{short(b, 70)}" ({len(b)} characters)'
                 for b in all_bullets if len(b) > 230]
        if long_:
            rep.warn("bullets that run past about two lines; split or cut them:",
                     long_[:limit])

    # --- summary
    for (s,) in summaries:
        words = len(plain(s).split())
        if words > 80:
            rep.warn(f"summary has {words} words; VDAB advises at most five lines "
                     "(about 60 to 70 words)")
        else:
            rep.ok(f"summary is {words} words")

    text = plain(src)
    low = text.lower()

    # --- claims
    found, spans = [], []
    for c in sorted(CLAIMS, key=len, reverse=True):
        for m in re.finditer(r"(?<![\w-])" + re.escape(c) + r"(?![\w-])", low):
            if any(a <= m.start() < b for a, b in spans):
                continue
            spans.append((m.start(), m.end()))
            ctx = text[max(0, m.start() - 30): m.end() + 30]
            found.append(f'"{c}" in "…{ctx.strip()}…"')
            break
    if found:
        rep.warn("claims a reader cannot check; show them with an example or "
                 "leave them out:", found[:limit])
    else:
        rep.ok("no stock self-descriptions (team player, gedreven, ...)")

    # --- personal data and references
    for pattern, msg, sev in PERSONAL:
        if re.search(pattern, low):
            (rep.warn if sev == "warn" else rep.info)(msg)
    if REFERENCES.search(low):
        rep.warn('"references available on request": leave it out, recruiters assume it')

    # --- dates
    dates = [plain(e[0]) for e in entries if plain(e[0])]
    named = [d for d in dates if re.search(r"\b(" + MONTHS + r")\b", d, re.I)]
    numeric = [d for d in dates if re.search(r"\b\d{1,2}[/.]\d{4}\b|\b\d{4}-\d{2}\b", d)]
    if named and numeric:
        rep.warn("mixed date styles: " + ", ".join(sorted({named[0], numeric[0]}))
                 + "; pick one")
    hyphen = [d for d in dates if re.search(r"\d\s?-\s?(\d|\w)", d)
              and not re.search(r"\d{4}-\d{2}", d)]
    if hyphen:
        rep.warn("date ranges with a hyphen; use an en dash (– or --): "
                 + ", ".join(hyphen[:3]))
    if dates and not (named and numeric) and not hyphen:
        rep.ok(f"{len(dates)} date ranges in one style")

    # --- repeated words
    marked = plain_marked(src)
    reps = {m.group(0) for m in re.finditer(r"\b([A-Za-zÀ-ÿ]{2,})\s+\1\b", marked, re.I)}
    if reps:
        rep.warn("repeated words: " + ", ".join(sorted(reps)[:5]))

    rep.info("spelling is not checked: run LanguageTool or your editor's spell checker")


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("tex", nargs="+", type=Path, help="main .tex file(s), e.g. src/en/cv.tex")
    ap.add_argument("--all", action="store_true", help="list every case, not the first five")
    ap.add_argument("--strict", action="store_true", help="exit 1 when there is advice")
    ap.add_argument("--ascii", action="store_true", help="plain ASCII markers")
    args = ap.parse_args()
    rep = Report(args.ascii)
    for t in args.tex:
        lint(t, rep, args.all)
    print(f"\n{rep.advice} point(s) of advice")
    sys.exit(1 if args.strict and rep.advice else 0)


if __name__ == "__main__":
    main()
