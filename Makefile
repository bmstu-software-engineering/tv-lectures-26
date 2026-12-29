SRC := assets/lectures/src
ANSWERS := assets/answers
CONFIG ?= tv-rk3

.PHONY: all lectures answers seminars
all: lectures answers seminars

lectures:
	tectonic --outdir . $(SRC)/tv-lectures.tex
	mv tv-lectures.pdf tv-lectures-26.pdf

answers:
	mkdir -p latex.out generated
	ruby $(ANSWERS)/src/generate.rb $(ANSWERS)/configs/$(CONFIG).yaml > latex.out/$(CONFIG)-answers.tex
	tectonic --outdir generated latex.out/$(CONFIG)-answers.tex

seminars:
	tectonic --outdir . assets/seminars/src/tv-seminars.tex
	mv tv-seminars.pdf tv-seminars-26.pdf
