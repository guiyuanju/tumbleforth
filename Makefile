STORY_ARCS = 01-duskcc
ARTICLES_WITH_TGZ = \
	01-duskcc/01-buckleup \
	01-duskcc/02-baremetal \
	01-duskcc/03-onesector \
	01-duskcc/04-wordsshell \
	01-duskcc/05-dolookup \
	01-duskcc/06-taletwostacks \
	01-duskcc/07-babywalk \
	01-duskcc/08-immediate \
	01-duskcc/09-dusktillc \
	01-duskcc/10-beast \
	01-duskcc/11-eye
ARTICLES = \
	$(ARTICLES_WITH_TGZ)

BUNDLEDIR = bundles
OUTHTML = $(addsuffix .html, $(ARTICLES))
OUTTGZ = $(addsuffix .tar.gz, $(ARTICLES_WITH_TGZ))
STORIESTGZ = $(addprefix $(BUNDLEDIR)/, $(addsuffix .tar.gz, $(STORY_ARCS)))

.PHONY: all
all: $(OUTHTML) $(OUTTGZ)

.PHONY: bundles
bundles: $(OUTHTML) $(STORIESTGZ)

$(STORIESTGZ): $(BUNDLEDIR)/%.tar.gz: %
	mkdir -p $(BUNDLEDIR)
	tar zcf $@ --exclude "*.tar.gz" $<

$(OUTHTML): %.html: %.md
	markdown_py -x footnotes $< | cat header.html - footer.html > $@

$(OUTTGZ): %.tar.gz: %
	tar czf $@ $<

.PHONY: clean
clean:
	rm -f $(OUTHTML) $(OUTTGZ) $(STORIESTGZ)
