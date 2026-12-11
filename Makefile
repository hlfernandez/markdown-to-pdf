SHELL := /bin/bash
PREFIX ?= $(HOME)/.local
BIN := $(CURDIR)/bin/md2pdf
OUT := $(CURDIR)/examples/out

.PHONY: all install examples test clean

all: test

install:
	@mkdir -p "$(PREFIX)/bin"
	ln -sf "$(BIN)" "$(PREFIX)/bin/md2pdf"
	@echo "Instalado: $(PREFIX)/bin/md2pdf"

examples:
	@mkdir -p "$(OUT)"
	"$(BIN)" -s ficha -c examples/extra.css examples/ficha.md -o "$(OUT)/ficha.pdf"
	"$(BIN)" -s cheatsheet examples/cheatsheet.md -o "$(OUT)/cheatsheet.pdf"
	"$(BIN)" examples/ficha.md examples/cheatsheet.md -o "$(OUT)/concatenado.pdf"

test: examples
	@test "$$(pdfinfo "$(OUT)/ficha.pdf" | awk '/^Pages:/ {print $$2}')" = "2"
	@test "$$(pdfinfo "$(OUT)/cheatsheet.pdf" | awk '/^Pages:/ {print $$2}')" = "1"
	@echo "OK: ficha 2 páxinas, cheatsheet 1 páxina"

clean:
	rm -rf "$(OUT)"
