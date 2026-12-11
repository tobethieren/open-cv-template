# Open CV Template -- build commands (Linux, macOS, WSL).
# Windows without make: use build.ps1 with the same target names.

LATEXMK = latexmk
FLAGS   = -xelatex -interaction=nonstopmode -halt-on-error -file-line-error
PYTHON ?= python3
PDFS    = build/cv-en.pdf build/letter-en.pdf build/cv-nl.pdf build/brief-nl.pdf

.PHONY: all en nl check previews clean

all: en nl

en:
	mkdir -p build/en
	cd src/en && $(LATEXMK) $(FLAGS) -outdir=../../build/en cv.tex letter.tex
	cp build/en/cv.pdf build/cv-en.pdf
	cp build/en/letter.pdf build/letter-en.pdf

nl:
	mkdir -p build/nl
	cd src/nl && $(LATEXMK) $(FLAGS) -outdir=../../build/nl cv.tex brief.tex
	cp build/nl/cv.pdf build/cv-nl.pdf
	cp build/nl/brief.pdf build/brief-nl.pdf

# Read the PDFs the way an applicant tracking system does.
check: all
	$(PYTHON) tools/ats-check.py $(PDFS) --write-text build/text
	$(PYTHON) tools/cv-lint.py src/en/cv.tex src/nl/cv.tex

# Regenerate the README images (needs pdftoppm from poppler).
previews: all
	mkdir -p previews
	pdftoppm -r 110 -png build/cv-en.pdf previews/cv-en
	pdftoppm -r 110 -png build/letter-en.pdf previews/letter-en
	pdftoppm -r 110 -png build/cv-nl.pdf previews/cv-nl
	pdftoppm -r 110 -png build/brief-nl.pdf previews/brief-nl
	cp $(PDFS) previews/

clean:
	rm -rf build
