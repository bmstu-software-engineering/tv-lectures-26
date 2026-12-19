SRC := assets/lectures/src

.PHONY: all
all:
	tectonic --outdir . $(SRC)/tv-lectures.tex
	mv tv-lectures.pdf tv-lectures-26.pdf
