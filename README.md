# Open CV Template for LaTeX

A CV and a matching cover letter for engineers, in English and Dutch. The
layout is built so that applicant tracking systems (ATS) read every word, and
the repository includes a tool that checks this on your own PDF.

| CV, page 1 | CV, page 2 | Cover letter |
|---|---|---|
| [![CV page 1](previews/cv-en-1.png)](previews/cv-en.pdf) | [![CV page 2](previews/cv-en-2.png)](previews/cv-en.pdf) | [![Cover letter](previews/letter-en-1.png)](previews/letter-en.pdf) |

Dutch version: [cv](previews/cv-nl.pdf) and [motivatiebrief](previews/brief-nl.pdf).
The person, companies and university in the examples are fictional.

## What you get

- **A CV and a cover letter from one class.** Both read your details from one
  `profile.tex`, so name, contact line, fonts and colours always match.
- **ATS-safe by construction.** Icons, bullets, rules and tag frames are drawn
  as vector graphics, never as font characters, so the PDF text layer holds
  only your words. Dates share a line with the job they belong to, contact
  details sit in the page body, there is no automatic hyphenation, and the PDF
  metadata (title, author, subject, language) is filled in.
- **Two checkers you can run.** `tools/ats-check.py` reads your PDF with
  three independent text extractors and reports junk characters, missing
  contact details, reading-order problems and missing headings. Give it a
  vacancy and it lists the terms you do not mention yet. `tools/cv-lint.py`
  reads your .tex files the way a recruiter reads the content: duty-style
  bullets ("Responsible for"), bullets without a number, unverifiable claims
  ("team player", "gedreven"), personal data you do not need, mixed date styles.
- **A calm, dense layout.** Headings sit close to their own content, contact
  details line up in a grid, years line up in the date column, and a
  `spacing` option (`compact`, `normal`, `relaxed`) fits the same content on
  fewer or more lines without touching the layout code.
- **European conventions.** A4, CEFR language levels, single spacing after a
  full stop, dates written as "11 December 2026", photo optional, and the
  Dutch version uses Dutch command names.
- **Options instead of edits.** Accent colour, photo shape, tag style, font
  weight and icons are class options; you do not need to touch the layout code.
- **A writing guide.** [docs/cv-guide.md](docs/cv-guide.md) collects what
  research and European career services say about CVs and cover letters, with
  sources.

## Quick start

You need a recent TeX Live or MiKTeX with `latexmk` and `xelatex` (LuaLaTeX
also works). Python 3 is only needed for the checker.

```powershell
./build.ps1                 # Windows: build all four PDFs into build/
./build.ps1 -Target check   # build, then read the PDFs the way an ATS does
```

```bash
make                        # Linux, macOS, WSL
make check
```

The results are `build/cv-en.pdf`, `build/letter-en.pdf`, `build/cv-nl.pdf`
and `build/brief-nl.pdf`. Rename the one you send to something like
`Alex-Janssens-CV.pdf`.

For the checker, install at least one extractor:
`pip install pdfminer.six pymupdf` (pdftotext from poppler is used when present).

## Make it yours

| File (English / Dutch) | What goes in it |
|---|---|
| `src/en/profile.tex` / `src/nl/profiel.tex` | name, tagline, photo, contact line, PDF keywords |
| `src/en/cv.tex` / `src/nl/cv.tex` | class options, the short profile, the order of the sections |
| `src/en/sections/*.tex` / `src/nl/secties/*.tex` | the sections themselves |
| `src/en/letter.tex` / `src/nl/brief.tex` | recipient, subject and the text of the letter |

### Commands

| English | Dutch | Purpose |
|---|---|---|
| `\name{First}{Last}` | `\naam` | your name |
| `\tagline{...}` | `\tagline` | the line under your name: the job you want |
| `\photo{file}` | `\foto` | optional photo |
| `\contact{...}` | `\contactgegevens` | the contact line, filled with the items below |
| `\email` `\phone` `\linkedin` `\github` `\gitlab` `\orcid` `\website{url}{label}` `\location` `\details` | `\email` `\telefoon` `\linkedin` ... `\locatie` `\infos` | contact items with their icon |
| `\contactitem[icon]{text}` | same | any other contact item |
| `\keywords{...}` | `\trefwoorden` | keywords for the PDF metadata |
| `\makecvheader` | `\maakcvheader` | prints the header |
| `\cvsummary{...}` | `\cvsamenvatting` | the short profile under the header |
| `\cvsection[icon]{Title}` | `\cvsectie` | a section heading |
| `\cventry{dates}{title}{organisation}{location}{description}{tags}` | `\cvblok` | a job, degree or project, with the timeline rule |
| `\cvitem{label}{text}` | `\cvregel` | one line with a label on the left (skills, certificates) |
| `\cvtags{a, b, c}` | same | a row of tags on its own |
| `\cvicon{name}` | same | an icon anywhere in the text |
| `\makeletterheader` | `\maakbriefheader` | the letter header |
| `\recipient` `\subject` `\letterplace` `\letterdate` `\signature` `\enclosure` | `\ontvanger` `\onderwerp` `\plaats` `\briefdatum` `\handtekening` `\bijlage` | letter details |
| `\opening{Dear ...,}` `\closing{Kind regards,}` | `\aanhef` `\afsluiting` | start and end of the letter |

Every argument of `\cventry` may be left empty, e.g. `\cventry{2024}{Title}{}{}{}{}`.

### Class options

Set them in the `\documentclass[...]` line of `cv.tex` or `letter.tex`.

| Option | Values | Default |
|---|---|---|
| `lang` | `en`, `nl` | `en` |
| `type` | `cv`, `letter` | `cv` |
| `accent` | `navy`, `blue`, `teal`, `green`, `burgundy`, `slate`, `black`, or an HTML colour such as `2E5E4E` | `navy` |
| `photo` | `true`, `false` | on for a CV, off for a letter |
| `photoshape` | `square`, `rounded`, `circle` | `square` |
| `photosize` | a length | `2.7cm` |
| `tags` | `chips` (framed), `text` (separated by dots) | `chips` |
| `weight` | `light` (as in version 1), `regular` (darker, prints heavier) | `light` |
| `icons` | `true`, `false` | `true` |
| `header` | `left`, `center` (used when there is no photo) | `left` |
| `fontsize` | `10pt`, `11pt`, `12pt` | `10pt` |
| `datewidth` | width of the date column | `2.55cm` |
| `margin` | page margin left and right | `1.5cm` |
| `footer` | `true`, `false` (name and page number, only on documents of two pages or more) | `true` |
| `spacing` | `compact`, `normal`, `relaxed` (vertical space and line spacing) | `normal` |
| `contactlayout` | `grid` (aligned columns, as many as fit), `flow` (one running line) | `grid` |

`spacing=compact` is the quickest way to pull a last line back onto page one.
For finer control, set the lengths in the preamble after the class:
`\cvsectionskip` (above a heading), `\cvheadingskip` (below it),
`\cventryskip` (between entries) and `\cvitemskip` (between one-line items).

### Icons

Section and contact icons are given by name: `experience`, `education`,
`skills`, `languages`, `projects`, `certificates`, `publications`,
`volunteering`, `interests`, `strengths`, `references`, `profile`, `awards`,
`research`, `code`, `chip`, `bolt`, `lightbulb`, `heart`, `tools`,
`briefcase`, `email`, `phone`, `landline`, `location`, `website`, `link`,
`info`, `car`, `calendar`, `user`, `linkedin`, `github`, `gitlab`, `orcid`,
`researchgate`.

They are the Font Awesome 5 glyphs from version 1, converted to vector paths.
To add one, put a line in `tools/make-icons.py` and run
`python tools/make-icons.py` (needs `pip install fonttools`).

## How ATS-safe is it?

What the template guarantees, and what `tools/ats-check.py` verifies on every
PDF:

- the text layer contains no icon-font characters, unmapped glyphs or
  ligature characters;
- three different extractors (pdftotext, pdfminer, PyMuPDF) agree on the
  reading order;
- your name, e-mail address and phone number come out at the top;
- headings are standard words ("Experience", "Werkervaring") that parsers
  look for;
- each date range sits on the same line as its job title;
- no word is broken by hyphenation or wide letter spacing;
- title, author, subject and language are set in the PDF metadata.

What no template can promise is how one vendor's parser maps that text onto
its own form fields. Most early rejections come from knockout questions in the
application form (work permit, required diploma, notice period) and from human
screening, not from the layout. So also fill in the form fields carefully, use
the words of the vacancy, and send a PDF unless the employer asks for Word.

Check your own CV after every change:

```powershell
python tools/ats-check.py build/cv-en.pdf --job vacancy.txt
```

`--job` takes the vacancy as a text file and lists the technical terms and
word pairs you do not mention yet. Try it with `tools/example-vacancy.txt`.
`--write-text DIR` saves what each extractor read, so you can see your CV
through the eyes of a parser.

## Content check

A parser reading your CV correctly is half the work; the other half is a
person who decides in under a minute. `tools/cv-lint.py` reads your sources
and gives advice on what that person notices:

```powershell
python tools/cv-lint.py src/en/cv.tex
```

```text
src/en/cv.tex
  ✔ bullets open with an action verb, not a duty
  ✔ 12 of 13 bullets contain a number (92%)
  ✔ summary is 49 words
  ✔ no stock self-descriptions (team player, gedreven, ...)
  ✔ 10 date ranges in one style
```

It knows English and Dutch. It does not check spelling: run a spell checker
too, because in a Belgian experiment a few spelling errors cost 7 percentage
points of interview chance ([Sterkens et al., 2023](https://doi.org/10.1371/journal.pone.0283280)).

## Writing guide

[docs/cv-guide.md](docs/cv-guide.md) covers what recruiters look at first,
length and structure in Europe, personal details per country, how to write
bullet points as an engineer, how to show who you are without adjectives,
skills and languages, and how to write a cover letter that adds to the CV.
Each claim links to its source, and European experiments (Belgium,
Germany, Sweden, Norway) are preferred over American surveys.

## Project structure

```text
.
├── assets/
│   ├── fonts/            Source Sans Pro (SIL Open Font License)
│   └── images/           photo placeholder
├── docs/cv-guide.md      writing guide
├── previews/             images and PDFs used in this README
├── src/
│   ├── en/               profile.tex, cv.tex, letter.tex, sections/
│   ├── nl/               profiel.tex, cv.tex, brief.tex, secties/
│   └── shared/           opencv.cls, opencv-nl.def, opencv-icons.tex
├── tools/
│   ├── ats-check.py      reads a PDF the way an ATS does
│   ├── cv-lint.py        checks the content the way a recruiter reads it
│   ├── make-icons.py     regenerates the vector icons
│   └── example-vacancy.txt
├── build.ps1, Makefile   build commands
└── .github/workflows/    builds and checks every push
```

## Moving from version 1

Version 2 replaces the macro files with one class. The content of your
sections carries over; the commands change as follows. If you still need
version 1, it is in the history:
[commit 94bafe8](https://github.com/tobethieren/open-cv-template/tree/94bafe8).

| Version 1 | Version 2 |
|---|---|
| `\input{../shared/cv-style-en}` | `\documentclass[lang=en]{../shared/opencv}` |
| `\name`, `\tagline`, `\socialinfo{...}` after `\begin{document}` | the same in `profile.tex`, before `\begin{document}`; `\socialinfo` is now `\contact` |
| `\photo{2.5cm}{file}` | `\photo{file}` and the option `photosize=2.5cm` |
| `\mobile`, `\address` | `\phone`, `\location` |
| `\sectiontitle{Title}{\faIcon}` | `\cvsection[icon]{Title}` |
| `\experienceentry{Summer}{Title}{Company}{City}{2025}{...}{tags}` | `\cventry{Jul 2025 – Aug 2025}{Title}{Company}{City}{...}{tags}` |
| `\educationentry`, `\volunteerentry`, `\project` | `\cventry` |
| `\keywordentry{Label}{text}` in `keywords` | `\cvitem{Label}{text}` |
| `\twocolumnsection` | removed: side-by-side columns confuse parsers |
| `\makecvfooter{...}{...}{...}` | automatic; option `footer=false` to hide |

## Licence and credits

The template is distributed under the **LaTeX Project Public License, version
1.3c or later**; see `LICENSE` and `manifest.txt`.

- Source Sans Pro by Adobe, SIL Open Font License 1.1 (`assets/fonts/LICENSE.txt`).
- Icons from [Font Awesome Free 5](https://fontawesome.com) by Fonticons, Inc.,
  [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), converted to
  vector paths in `src/shared/opencv-icons.tex`.

This repository started as a rewrite of an older public CV layout that had
become hard to run on modern LaTeX installations. If you recognise the
original source or inspiration of that layout, please open an issue or
discussion on GitHub so a proper attribution can be added.
