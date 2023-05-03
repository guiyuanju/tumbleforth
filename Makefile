STORY_ARCS = 01-duskcc
ARTICLES_WITH_TGZ = \
	01-duskcc/01-buckleup \
	01-duskcc/02-baremetal \
	01-duskcc/03-onesector \
	01-duskcc/04-wordsshell \
	01-duskcc/05-dolookup \
	01-duskcc/06-taletwostacks \
	01-duskcc/07-babywalk \
	01-duskcc/08-immediate
ARTICLES = \
	$(ARTICLES_WITH_TGZ)

OUTDIR = website
OUTHTML = $(addprefix $(OUTDIR)/, $(addsuffix .html, $(ARTICLES)))
OUTTGZ = $(addprefix $(OUTDIR)/, $(addsuffix .tar.gz, $(ARTICLES_WITH_TGZ)))
ALLCSS = $(OUTDIR)/main.css $(addprefix $(OUTDIR)/, $(addsuffix /main.css, $(STORY_ARCS)))

.PHONY: all
all: $(OUTHTML) $(OUTTGZ) $(ALLCSS) $(OUTDIR)/index.html

$(OUTDIR)/index.html: index.html
	cp $< $@

$(ALLCSS): main.css
	mkdir -p `dirname $@`
	cp main.css $@

$(OUTHTML): $(OUTDIR)/%.html: %.md
	mkdir -p `dirname $@`
	markdown_py -x footnotes $< | cat header.html - footer.html > $@

$(OUTTGZ): $(OUTDIR)/%.tar.gz: %
	tar czf $@ $<

.PHONY: clean
clean:
	rm -rf website
