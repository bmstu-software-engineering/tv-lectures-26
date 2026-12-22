SRC := assets/lectures/src
ANSWERS := assets/answers
CONFIG ?= tv-rk3

.PHONY: all lectures answers
all: lectures answers

lectures:
	tectonic --outdir . $(SRC)/tv-lectures.tex
	mv tv-lectures.pdf tv-lectures-26.pdf

answers:
	mkdir -p latex.out generated
	ruby $(ANSWERS)/src/generate.rb $(ANSWERS)/configs/$(CONFIG).yaml > latex.out/$(CONFIG)-answers.tex
	tectonic --outdir generated latex.out/$(CONFIG)-answers.tex

RAW_DIR      ?= assets/raw
JPEG_QUALITY ?= 100

# в конце строк с ?= не должно быть комментария: пробелы перед '#' попадают в значение

ifeq ($(OS),Windows_NT)
  probe      = $(shell where $(1) 2>NUL)
  CANDIDATES = magick ffmpeg
else
  probe      = $(shell command -v $(1) 2>/dev/null)
  CANDIDATES = magick sips heif-convert convert ffmpeg
endif

HEIC2JPG ?= $(firstword $(foreach c,$(CANDIDATES),$(if $(call probe,$(c)),$(c))))

ifeq ($(strip $(HEIC2JPG)),)
  CONVERT_CMD =
else ifeq ($(HEIC2JPG),magick)
  CONVERT_CMD = magick "$<" -auto-orient -quality $(JPEG_QUALITY) -sampling-factor 1x1 "$@"
else ifeq ($(HEIC2JPG),convert)
  CONVERT_CMD = convert "$<" -auto-orient -quality $(JPEG_QUALITY) -sampling-factor 1x1 "$@"
else ifeq ($(HEIC2JPG),sips)
  ifeq ($(JPEG_QUALITY),100)
    SIPS_QUALITY = best
  else
    SIPS_QUALITY = $(JPEG_QUALITY)
  endif
  CONVERT_CMD = sips -s format jpeg -s formatOptions $(SIPS_QUALITY) "$<" --out "$@" >/dev/null
else ifeq ($(HEIC2JPG),heif-convert)
  CONVERT_CMD = heif-convert -q $(JPEG_QUALITY) "$<" "$@"
else ifeq ($(HEIC2JPG),ffmpeg)
  CONVERT_CMD = ffmpeg -hide_banner -loglevel error -y -i "$<" -map_metadata 0 -q:v 1 -pix_fmt yuv444p "$@"
else
  CONVERT_CMD = $(HEIC2JPG) "$<" "$@"
endif

rwildcard = $(foreach d,$(wildcard $(1:=/*)),$(call rwildcard,$d,$2) $(filter $(subst *,%,$2),$d))

HEIC_SOURCES := $(sort $(call rwildcard,$(RAW_DIR),*.heic) $(call rwildcard,$(RAW_DIR),*.HEIC))
JPEG_TARGETS := $(patsubst %.heic,%.jpg,$(patsubst %.HEIC,%.jpg,$(HEIC_SOURCES)))

.PHONY: convert
.DELETE_ON_ERROR:

convert: $(JPEG_TARGETS)

ifneq ($(strip $(CONVERT_CMD)),)

%.jpg: %.heic
	$(CONVERT_CMD)

%.jpg: %.HEIC
	$(CONVERT_CMD)

else

%.jpg: %.heic
	@echo "HEIC converter not found in PATH, set HEIC2JPG=<cmd>" >&2
	@exit 1

%.jpg: %.HEIC
	@echo "HEIC converter not found in PATH, set HEIC2JPG=<cmd>" >&2
	@exit 1

endif
