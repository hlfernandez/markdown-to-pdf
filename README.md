# md2pdf

**Galego** · [English](README.en.md)

Utilidade para converter Markdown en PDF con **pandoc + WeasyPrint** e un tema CSS reutilizable.

Nace para substituír as funcións `md2pdf` e `md2pdfWithStyle` do `.bashrc` e para deixar de copiar CSS entre proxectos. A idea é ter poucos temas na libraría (`base`, `ficha`, `cheatsheet` e, máis adiante, `libro`) e usar un `extra.css` só cando un documento necesite un axuste puntual.

## Estado

**v0.1.2** — temas `base`, `ficha` e `cheatsheet`. As táboas xenéricas usan anchos automáticos; as táboas específicas da ficha (datos, características, rúbrica e eixes) manteñen anchos fixos. `libro.css` queda para unha iteración posterior.

## Requisitos

- `pandoc` ≥ 3.1
- `weasyprint` ≥ 60
- `pdfinfo` (poppler-utils) só para `make test`
- Fontes DejaVu (ou equivalentes)

O repo trae un `environment.yml` para crear un entorno conda reproducible:

```bash
conda env create -f environment.yml
conda activate md2pdf
```

Se xa tes un entorno con `pandoc` e `weasyprint`, podes usalo directamente. O script procura primeiro no `PATH` e, se non atopa os binarios, cae a `conda run -n "$MD2PDF_ENV"` (por defecto, `paperdown`).

## Instalación

```bash
cd /home/hlfernandez/opt/git/md2pdf
make install
```

Isto crea un symlink en `~/.local/bin/md2pdf`. Comproba que `~/.local/bin` está no `PATH`.

> **Importante:** se aínda tes as funcións `md2pdf` ou `md2pdfWithStyle` no `.bashrc`, teñen prioridade sobre o binario. Elimínaas (ou renomínaas) e executa `hash -r` ou abre unha shell nova.

## Uso

```bash
md2pdf documento.md                     # tema base
md2pdf -s ficha ficha.md                # tema ficha
md2pdf -s ficha -c extra.css ficha.md   # tema + CSS puntual
md2pdf --toc --numbered -s base libro.md
md2pdf a.md b.md -o libro.pdf           # concatena varios nun só PDF
md2pdf --list-styles
```

### Opcións

| Opción | Descrición |
|---|---|
| `-s, --style NOME\|RUTA` | Tema da libraría (`base`, `ficha`, `cheatsheet`) ou ruta a un `.css`. Por defecto `base`. |
| `-c, --css RUTA` | CSS extra para ese documento. Pódese repetir. Cárgase despois do tema. |
| `-o, --output FICHEIRO` | PDF de saída. Con varios inputs, concaténaos nun único PDF. |
| `--toc` | Engade índice. |
| `-N, --number-sections` | Numera as seccións (alias `--numbered`). |
| `-M, --metadata CLAVE:VALOR` | Metadatos de pandoc. Pódese repetir. |
| `-q, --quiet` | Silencia os avisos de pandoc. |
| `-v, --verbose` | Mostra información de depuración. |
| `--list-styles` | Lista os temas dispoñibles. |
| `--version`, `-h, --help` | Versión e axuda. |

### Varios ficheiros

- `md2pdf a.md b.md` → `a.pdf` e `b.pdf`.
- `md2pdf a.md b.md -o libro.pdf` → un único PDF concatenado.
- `md2pdf a.md -o salida.pdf` → un único PDF.

O comportamento de concatenación é o de pandoc: os documentos únense na orde indicada. Se necesitas saltos de páxina entre ficheiros, engade `<div class="pagebreak"></div>` ao final de cada un.

## Temas

| Tema | Formato | Uso típico |
|---|---|---|
| `base` | A4 vertical, 11 pt, marxes 2,5 cm | Documentos, apuntes, memorias |
| `ficha` | A4 vertical, 8,8 pt, marxes 1,2 cm | Fichas de avaliación/defensa, rúbricas e notas |
| `cheatsheet` | A4 apaisado, 9,5 pt, 2 columnas | Follas de referencia dunha páxina |

### Resolución do estilo

1. `-s ruta/absoluta.css` ou `-s ./mi.css` → úsase esa ruta.
2. `-s ficha` → `$MD2PDF_HOME/css/ficha.css`.
3. Sen `-s` → `$MD2PDF_HOME/css/base.css`.
4. `-c` engade CSS extra **só** para ese documento.

## Arquitectura do CSS

Cada tema importa a base e só engade o específico:

```css
/* css/ficha.css */
@import "base.css";

@page {
  margin: 1.15cm 1.4cm 1.2cm 1.4cm;
}
```

Isto evita duplicar tipografía, táboas, código, numeración de páxinas, etc.

### Cabeceira e numeración

En `base.css`:

```css
h1 { string-set: chapter content(); }

@page {
  @top-center { content: string(chapter); }
  @bottom-center { content: counter(page); }
}
```

A cabeceira mostra o `h1` da sección actual. Na primeira páxina ocúltanse cabeceira e número. Un `extra.css` pode sobrescribir a cabeceira:

```css
@page {
  @top-center { content: "Nome do proxecto"; }
}
```

### Portada e bloque de título

`base.css` oculta `#title-block-header` para evitar duplicar o `h1`. Se un tema quere unha portada, pode reactivalo:

```css
#title-block-header {
  display: block;
  text-align: center;
  break-after: page;
}
```

### Tamaño e marxes

Non uses `-V geometry=...` nin `-V fontsize=...`: son opcións orientadas a LaTeX e WeasyPrint ignóraas. O equivalente é CSS:

```css
@page { size: A4; margin: 2.5cm; }
html { font-size: 11pt; }
```

### Título e metadatos

Se o documento ten YAML front matter, respectase o `title`:

```yaml
---
title: "O meu documento"
---
```

Se non o ten, o script pasa como título o nome do ficheiro para evitar o aviso de pandoc. O bloque de título non se mostra por defecto.

## Examples

```bash
make examples
```

Xera en `examples/out/`:

- `ficha.pdf` — tema `ficha` + `examples/extra.css`.
- `cheatsheet.pdf` — tema `cheatsheet`.
- `concatenado.pdf` — dous ficheiros nun só PDF co tema `base`.

`make test` comproba que a ficha ten 2 páxinas e o cheatsheet 1.

## Variables de entorno

| Variable | Por defecto | Descrición |
|---|---|---|
| `MD2PDF_HOME` | directorio pai de `bin/` | Localización da libraría de CSS. |
| `MD2PDF_ENV` | `paperdown` | Entorno conda de reserva se `pandoc`/`weasyprint` non están no `PATH`. |

## Solución de problemas

- **`md2pdf: estilo descoñecido`** — usa `--list-styles` ou pasa unha ruta a un `.css`.
- **`non atopo pandoc/weasyprint`** — activa un entorno con ambos binarios ou define `MD2PDF_ENV`.
- **Seguir executando a función antiga** — elimina `md2pdf`/`md2pdfWithStyle` do `.bashrc` e executa `hash -r`.
- **`@import "base.css"` non resolve** — o script pasa rutas absolutas ao CSS; se usas o CSS fóra do script, pasa tamén a ruta absoluta de `base.css`.
- **Aviso de título baleiro** — engade `title` ao YAML; se non, o script usa o nome do ficheiro.
- **Imaxes relativas** — o script engade `--resource-path` co directorio de cada input. Se usas unha ruta pouco habitual, executa desde o directorio do documento.
- **Avisos de WeasyPrint sobre `gap` ou `overflow-x`** — veñen do CSS por defecto da plantilla HTML de pandoc, non dos temas; podes ignoralos. `-q` silencia os avisos de pandoc, pero non os do motor PDF.

## Folla de ruta

- `libro.css`: portada, TOC, capítulos e numeración específica de libro.
- Migrar os proxectos de DAGSS para usar os temas da libraría:
  - fichas: `md2pdf -s ficha ficha.md`
  - cheatsheet: `md2pdf -s cheatsheet cheatsheet.md`
  - documentos con axustes: `md2pdf -s base -c extra.css documento.md`
- Valorar un `--local` explícito para autodetectores de CSS (non por defecto).

## Licenza

MIT. Consulta [`LICENSE`](LICENSE).
