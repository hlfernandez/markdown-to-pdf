# md2pdf

[Galego](README.md) · **English**

A utility for converting Markdown to PDF with **pandoc + WeasyPrint** and a reusable CSS theme.

It was created to replace the `md2pdf` and `md2pdfWithStyle` functions in `.bashrc` and to stop copying CSS between projects. The idea is to keep a small set of themes in the library (`base`, `ficha`, `cheatsheet`, and later `libro`) and use an `extra.css` only when a document needs a one-off tweak.

## Status

**v0.1.2** — `base`, `ficha`, and `cheatsheet` themes. Generic tables use automatic widths; the ficha-specific tables (data, characteristics, rubric, and two-axis tables) keep fixed widths. `libro.css` is planned for a later iteration.

## Requirements

- `pandoc` ≥ 3.1
- `weasyprint` ≥ 60
- `pdfinfo` (poppler-utils) only for `make test`
- DejaVu fonts (or equivalents)

The repo includes an `environment.yml` to create a reproducible conda environment:

```bash
conda env create -f environment.yml
conda activate md2pdf
```

If you already have an environment with `pandoc` and `weasyprint`, you can use it directly. The script looks on `PATH` first and, if it cannot find the binaries, falls back to `conda run -n "$MD2PDF_ENV"` (default: `paperdown`).

## Installation

```bash
cd /home/hlfernandez/opt/git/md2pdf
make install
```

This creates a symlink at `~/.local/bin/md2pdf`. Make sure `~/.local/bin` is on your `PATH`.

> **Important:** if you still have the `md2pdf` or `md2pdfWithStyle` functions in `.bashrc`, they take precedence over the binary. Remove them (or rename them) and run `hash -r`, or open a new shell.

## Usage

```bash
md2pdf documento.md                     # base theme
md2pdf -s ficha ficha.md                # ficha theme
md2pdf -s ficha -c extra.css ficha.md   # theme + one-off CSS
md2pdf --toc --numbered -s base libro.md
md2pdf a.md b.md -o libro.pdf           # concatenate several into one PDF
md2pdf --list-styles
```

### Options

| Option | Description |
|---|---|
| `-s, --style NAME\|PATH` | Library theme (`base`, `ficha`, `cheatsheet`) or path to a `.css` file. Defaults to `base`. |
| `-c, --css PATH` | Extra CSS for that document. Can be repeated. Loaded after the theme. |
| `-o, --output FILE` | Output PDF. With multiple inputs, concatenates them into a single PDF. |
| `--toc` | Add a table of contents. |
| `-N, --number-sections` | Number sections (alias `--numbered`). |
| `-M, --metadata KEY:VALUE` | Pandoc metadata. Can be repeated. |
| `-q, --quiet` | Silence pandoc warnings. |
| `-v, --verbose` | Show debug information. |
| `--list-styles` | List available themes. |
| `--version`, `-h, --help` | Version and help. |

### Multiple files

- `md2pdf a.md b.md` → `a.pdf` and `b.pdf`.
- `md2pdf a.md b.md -o libro.pdf` → a single concatenated PDF.
- `md2pdf a.md -o salida.pdf` → a single PDF.

Concatenation behaves like pandoc: documents are joined in the order given. If you need page breaks between files, add `<div class="pagebreak"></div>` at the end of each one.

## Themes

| Theme | Format | Typical use |
|---|---|---|
| `base` | A4 portrait, 11 pt, 2.5 cm margins | Documents, lecture notes, reports |
| `ficha` | A4 portrait, 8.8 pt, 1.2 cm margins | Assessment/defence sheets, rubrics, and notes |
| `cheatsheet` | A4 landscape, 9.5 pt, 2 columns | One-page reference sheets |

### Style resolution

1. `-s path/to/file.css` or `-s ./my.css` → that path is used.
2. `-s ficha` → `$MD2PDF_HOME/css/ficha.css`.
3. No `-s` → `$MD2PDF_HOME/css/base.css`.
4. `-c` adds extra CSS **only** for that document.

## CSS architecture

Each theme imports the base and only adds what is specific:

```css
/* css/ficha.css */
@import "base.css";

@page {
  margin: 1.15cm 1.4cm 1.2cm 1.4cm;
}
```

This avoids duplicating typography, tables, code, page numbering, etc.

### Running header and page numbers

In `base.css`:

```css
h1 { string-set: chapter content(); }

@page {
  @top-center { content: string(chapter); }
  @bottom-center { content: counter(page); }
}
```

The running header shows the `h1` of the current section. The header and page number are hidden on the first page. An `extra.css` can override the header:

```css
@page {
  @top-center { content: "Project name"; }
}
```

### Cover page and title block

`base.css` hides `#title-block-header` to avoid duplicating the `h1`. If a theme wants a cover page, it can re-enable it:

```css
#title-block-header {
  display: block;
  text-align: center;
  break-after: page;
}
```

### Page size and margins

Do not use `-V geometry=...` or `-V fontsize=...`: they are LaTeX-oriented options and WeasyPrint ignores them. The equivalent is CSS:

```css
@page { size: A4; margin: 2.5cm; }
html { font-size: 11pt; }
```

### Title and metadata

If the document has YAML front matter, its `title` is respected:

```yaml
---
title: "My document"
---
```

If it does not, the script uses the file name as the title to avoid pandoc's warning. The title block is not shown by default.

## Examples

```bash
make examples
```

Generates the following in `examples/out/`:

- `ficha.pdf` — `ficha` theme + `examples/extra.css`.
- `cheatsheet.pdf` — `cheatsheet` theme.
- `concatenado.pdf` — two files in a single PDF using the `base` theme.

`make test` checks that the ficha has 2 pages and the cheatsheet has 1.

## Environment variables

| Variable | Default | Description |
|---|---|---|
| `MD2PDF_HOME` | parent directory of `bin/` | Location of the CSS library. |
| `MD2PDF_ENV` | `paperdown` | Fallback conda environment if `pandoc`/`weasyprint` are not on `PATH`. |

## Troubleshooting

- **`md2pdf: estilo descoñecido`** — use `--list-styles` or pass a path to a `.css` file.
- **`non atopo pandoc/weasyprint`** — activate an environment with both binaries or set `MD2PDF_ENV`.
- **The old function is still running** — remove `md2pdf`/`md2pdfWithStyle` from `.bashrc` and run `hash -r`.
- **`@import "base.css"` does not resolve** — the script passes absolute CSS paths; if you use the CSS outside the script, also pass the absolute path to `base.css`.
- **Empty title warning** — add `title` to the YAML; otherwise the script uses the file name.
- **Relative images** — the script adds `--resource-path` with each input's directory. If you use an unusual path, run from the document's directory.
- **WeasyPrint warnings about `gap` or `overflow-x`** — they come from pandoc's default HTML template CSS, not from the themes; you can ignore them. `-q` silences pandoc warnings, but not the PDF engine's.

## Roadmap

- `libro.css`: cover page, TOC, chapters, and book-specific page numbering.
- Migrate the DAGSS projects to use the library themes:
  - sheets: `md2pdf -s ficha ficha.md`
  - cheatsheet: `md2pdf -s cheatsheet cheatsheet.md`
  - documents with tweaks: `md2pdf -s base -c extra.css documento.md`
- Consider an explicit `--local` flag for CSS autodetection (off by default).

## License

MIT. See [`LICENSE`](LICENSE).
