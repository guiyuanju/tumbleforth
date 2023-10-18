STORY_ARCS = 01-duskcc
ARTICLES = \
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

OUTHTML = $(addsuffix .html, $(ARTICLES))

.PHONY: all
all: $(OUTHTML)

$(OUTHTML): %.html: %.md
	markdown_py -x footnotes $< | cat header.html - footer.html > $@

.PHONY: clean
clean:
	rm -f $(OUTHTML)
