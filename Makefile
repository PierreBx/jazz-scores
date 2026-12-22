# pip install -r requirements.txt, then: make
LILYPOND := $(shell python3 -c "import lilypond; print(lilypond.executable())")
SHEETS := $(patsubst sheets/%.ly,pdf/%.pdf,$(wildcard sheets/*.ly))

all: $(SHEETS)

pdf/%.pdf: sheets/%.ly $(wildcard style/*.ily)
	@mkdir -p pdf
	$(LILYPOND) --loglevel=WARN -I $(CURDIR)/style -I $(CURDIR)/fonts -o pdf/$* $<

clean:
	rm -rf pdf

.PHONY: all clean
