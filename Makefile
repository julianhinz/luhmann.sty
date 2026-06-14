# luhmann.sty Makefile
# Build all examples, generate galleries, run tests, prepare release.

themes := classic voss park kim castellano sato studio

.PHONY: all examples galleries tests release clean

all: examples galleries

# ---- Examples ---------------------------------------------------------

examples: $(foreach t,$(themes),example-$(t).pdf example-$(t)-dark.pdf)

example-%.pdf: example-%.tex example-body.tex luhmann.sty luhmann-base.sty
	latexmk -pdf -interaction=nonstopmode $<

# ---- Galleries --------------------------------------------------------

galleries: $(foreach t,$(themes),docs/gallery-$(t).png docs/gallery-modes-$(t).png) \
           docs/compare-titles.png docs/compare-sections.png \
           docs/compare-content.png docs/compare-lastslides.png

docs/gallery-%.png: example-%.pdf
	@mkdir -p docs/.tmp
	pdftoppm -r 100 -png $< docs/.tmp/$*
	-magick montage docs/.tmp/$*-01.png docs/.tmp/$*-03.png docs/.tmp/$*-04.png \
	  docs/.tmp/$*-05.png docs/.tmp/$*-06.png docs/.tmp/$*-07.png \
	  docs/.tmp/$*-09.png docs/.tmp/$*-11.png \
	  -tile 4x2 -geometry 720x405+10+10 -background "#202024" $@

docs/gallery-modes-%.png: example-%.pdf example-%-dark.pdf
	@mkdir -p docs/.tmp
	pdftoppm -r 100 -png example-$*.pdf docs/.tmp/$*-light
	pdftoppm -r 100 -png example-$*-dark.pdf docs/.tmp/$*-dark
	-magick montage docs/.tmp/$*-light-01.png docs/.tmp/$*-dark-01.png \
	  -tile 2x1 -geometry 800x450+10+10 -background "#202024" $@

docs/compare-titles.png: $(foreach t,$(themes),example-$(t).pdf)
	@mkdir -p docs/.tmp
	@for t in $(themes); do pdftoppm -r 150 -png -f 1 -l 1 example-$$t.pdf docs/.tmp/$$t-title; done
	-magick montage $(foreach t,$(themes),docs/.tmp/$(t)-title-01.png) \
	  -tile 4x2 -geometry 800x450+10+10 -background "#1a1a1c" $@

docs/compare-sections.png: $(foreach t,$(themes),example-$(t).pdf)
	@mkdir -p docs/.tmp
	@for t in $(themes); do pdftoppm -r 150 -png -f 3 -l 3 example-$$t.pdf docs/.tmp/$$t-section; done
	-magick montage $(foreach t,$(themes),docs/.tmp/$(t)-section-03.png) \
	  -tile 4x2 -geometry 800x450+10+10 -background "#1a1a1c" $@

docs/compare-content.png: $(foreach t,$(themes),example-$(t).pdf)
	@mkdir -p docs/.tmp
	@for t in $(themes); do pdftoppm -r 150 -png -f 4 -l 4 example-$$t.pdf docs/.tmp/$$t-content; done
	-magick montage $(foreach t,$(themes),docs/.tmp/$(t)-content-04.png) \
	  -tile 4x2 -geometry 800x450+10+10 -background "#1a1a1c" $@

docs/compare-lastslides.png: $(foreach t,$(themes),example-$(t).pdf)
	@mkdir -p docs/.tmp
	@for t in $(themes); do pdftoppm -r 150 -png -f 11 -l 11 example-$$t.pdf docs/.tmp/$$t-last; done
	-magick montage $(foreach t,$(themes),docs/.tmp/$(t)-last-11.png) \
	  -tile 4x2 -geometry 800x450+10+10 -background "#1a1a1c" $@

# ---- Tests ------------------------------------------------------------

tests: tests/smoke.pdf
tests/smoke.pdf: tests/smoke.tex tests/luhmann-color-smoke.sty tests/luhmann-font-smoke.sty \
                 tests/luhmann-inner-smoke.sty tests/luhmann-outer-smoke.sty \
                 luhmann.sty luhmann-base.sty
	TEXINPUTS=".:./tests:" latexmk -pdf -interaction=nonstopmode tests/smoke.tex

# ---- Release ----------------------------------------------------------

release: all
	mkdir -p luhmann
	cp luhmann.sty luhmann-base.sty \
	   luhmann-color-*.sty luhmann-font-*.sty luhmann-inner-*.sty luhmann-outer-*.sty \
	   example-*.tex example-body.tex example-*.pdf \
	   README.md CHANGELOG.md latexmkrc \
	   luhmann/
	cp -r docs luhmann/docs
	zip -r luhmann.zip luhmann
	rm -rf luhmann

# ---- Clean ------------------------------------------------------------

clean:
	latexmk -C
	rm -rf docs/.tmp luhmann luhmann.zip
	rm -f tests/smoke.aux tests/smoke.fls tests/smoke.fdb_latexmk tests/smoke.log \
	      tests/smoke.nav tests/smoke.out tests/smoke.snm tests/smoke.toc tests/smoke.pdf
