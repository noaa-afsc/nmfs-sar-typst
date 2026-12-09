# nmfs-sar-typst

A Quarto multi-format and brand extension for **NOAA Fisheries (NMFS) Marine Mammal Stock Assessment Reports (SARs)**, providing visually consistent, accessible output for Typst/PDF (`nmfs-sar-typst`) and HTML / Quarto Websites (`nmfs-sar-html`).

## What's Included

- **Authoritative NMFS Branding (`brand.yml`)**: Official color palettes and horizontal/corner logos sourced from `nmfs-opensci/NOAA-NMFS-Brand-Resources`, mapped to WCAG 2.1 AA/AAA semantic roles (`body-text` `#181818`, `heading` `#003087`, `caption` `#00559B`, `muted` `#44545F`, `link` `#056FB7`), paired with `STIX Two Text` body copy and `Source Sans 3` headings and tabular-numeral tables.
- **Typst / PDF format (`nmfs-sar-typst`)**: Dedicated cover page with upper-left NOAA Fisheries corner graphic, right-aligned running SAR header and `Page X of Y` footer, `jml-preprint`-aligned title/subtitle/author/affiliation/corresponding-author block, publication & render dates, `New Computer Modern` + `New Computer Modern Math`, booktabs tables in `Source Sans 3`, left-aligned captions, optional Lists of Figures/Tables (`lof: true`, `lot: true`), and optional artifact-tagged margin line numbers (`line-numbers: true`).
- **Website-Compatible HTML format (`nmfs-sar-html`)**: Works seamlessly both inside multi-stock **Quarto websites** (`project: type: website`, navbar with upper-left NOAA Fisheries logo, `#TOC`, alternate PDF download links) and as standalone HTML documents (upper-left NOAA logo header), featuring ragged-right prose and captions, accessible ORCID badges (`aria-label`), semantic `<ol>` affiliations, MathJax v4 STIX2 configuration, and Quarto 1.11 two-tone keyboard focus rings.
- **Accessibility & Scientific Filters (`filters/accessibility.lua`, `filters/caption-style.lua`)**: Inline/unnumbered math `alt` support (`[$...$]{alt="..."}`), Typst `{lang="..."}` propagation (e.g., for taxonomic binomials like `[Pakicetus inachus]{lang="la"}`), HTML `gt` table `id`/`headers` sanitization (WCAG 2.0 A 1.3.1), and toggleable full/hybrid caption colors (`color-captions: true|false`).
- **Backwards-Compatible Alias (`nmfs-sar-pdf-typst`)**: Existing SAR projects referencing `format: nmfs-sar-pdf-typst` continue rendering with v2 styling without breaking changes.

## Requirements

- **Quarto `>= 1.11.0`** (includes Typst `>= 0.15.1`, multi-standard PDF/UA-1 + PDF/A-2a support, diagram `fig-alt`, two-tone focus rings, and `axe-core` integration).
- **Fonts**:
  - HTML loads `STIX Two Text` and `Source Sans 3` automatically from Google Fonts via `brand.yml`.
  - Typst uses `New Computer Modern` and `New Computer Modern Math` (bundled with Typst) and automatically caches `Source Sans 3` from Google Fonts via `brand.yml`. Installing `Source Sans 3` locally is recommended for full italic weights, extended glyphs in tables, offline renders, and R plots rendered with `ragg_png`.

## Installing & Updating

Install from GitHub:

```bash
quarto add noaa-afsc/nmfs-sar-typst
```

To pull updates into an existing project:

```bash
quarto update noaa-afsc/nmfs-sar-typst
```

## Usage

### Standalone Document (`_quarto.yml`)

For single-document projects, include a minimal `_quarto.yml` so Quarto merges the extension's `brand.yml` in both `quarto render` and `quarto preview`:

```yaml
project:
  type: default
brand: _extensions/noaa-afsc/nmfs-sar/brand.yml
```

### Multi-Stock SAR Website (`project: type: website`)

For multi-stock SAR repositories (modeled on `noaa-afsc/nmfs-sar-template-repo`), configure `_quarto.yml` for a Quarto website:

```yaml
project:
  type: website
  render:
    - pakicetus-kohat-potwar/pakicetus-kohat-potwar.qmd
    - pakicetus-subathu-tethys/pakicetus-subathu-tethys.qmd

brand: _extensions/noaa-afsc/nmfs-sar/brand.yml

website:
  title: "Marine Mammal Stock Assessment Reports"
  navbar:
    left:
      - file: pakicetus-kohat-potwar/pakicetus-kohat-potwar.qmd
        text: Pakicetus - Kohat-Potwar Basin Stock
      - file: pakicetus-subathu-tethys/pakicetus-subathu-tethys.qmd
        text: Pakicetus - Subathu-Tethys Margin Stock

format:
  nmfs-sar-html:
    toc: true
```

Then configure each stock `.qmd` to render both HTML (website page) and Typst PDF (linked automatically under **Other Formats**):

```yaml
---
title: "Pakicetus (_Pakicetus inachus_): Kohat-Potwar Basin Stock"
subtitle: "Marine Mammal Stock Assessment Report — Fictional Demonstration Template"
date: today
publication-date: "2050-09-15"
nmfs-region: "Tethys Sea"
sar-year: 2050
common-name: "Pakicetus"
genus-species: "Pakicetus inachus"
stock-name: "Kohat-Potwar Basin Stock"
format:
  nmfs-sar-html: default
  nmfs-sar-typst:
    line-numbers: true
    pdf-standard: [a-2a, ua-1]
---
```

### SAR & Extension Options

| Option | Format | Default | Description |
| :--- | :--- | :--- | :--- |
| `nmfs-region` | Typst, HTML | `none` | NMFS Region (e.g., `"Alaska"`, `"West Coast"`) shown in running header / eyebrow |
| `sar-year` | Typst, HTML | `none` | Stock Assessment Report year |
| `common-name` | Typst | `none` | Species common name for running header |
| `genus-species` | Typst | `none` | Binomial scientific name (italicized automatically in running header) |
| `stock-name` | Typst, HTML | `none` | Stock designation |
| `publication-date` | Typst, HTML | `none` | Official SAR publication date (ISO `YYYY-MM-DD` formatted automatically) |
| `show-cover-logo` | Typst | `true` | Toggle the upper-left NOAA Fisheries corner graphic on page 1 |
| `color-captions` | Typst, HTML | `true` | Full brand caption color (`true`) or bold label + muted prose (`false`) |
| `line-numbers` | Typst | `false` | Margin line numbers (artifact-tagged for PDF/UA-1; `linenumbering` also supported) |
| `line-number-step` | Typst | `1` | Line-numbering interval (e.g., `5`) |
| `line-number-scope` | Typst | `"document"` | `"document"` or `"page"` |
| `lof` / `lot` | Typst | `false` | Include List of Figures / List of Tables |

## Brand Color Palette & Accessibility

All semantic text tokens in `brand.yml` are sourced from `nmfs-opensci/NOAA-NMFS-Brand-Resources` and verified against `#FFFFFF`:

| Token | Brand Color | Hex | Contrast vs. `#FFFFFF` | Usage |
| :--- | :--- | :--- | :--- | :--- |
| `body-text` | Body Color | `#181818` | 17.76:1 (AAA) | Body prose |
| `heading` | NOAA Sky | `#003087` | 11.85:1 (AAA) | Title, headings, focus ring, table rules |
| `muted` | Shark Gray | `#44545F` | 7.84:1 (AAA) | Subtitle, affiliations, headers/footers, line numbers |
| `caption` | Deep Sea Blue | `#00559B` | 7.57:1 (AAA) | Captions, table column headers |
| `link` | Medium Sea Blue | `#056FB7` | 5.30:1 (AA) | Links (always underlined in prose for WCAG 1.4.1) |

### Validation

- **PDF/UA-1 & PDF/A-2a**: Install veraPDF (`quarto install verapdf`) and enable `pdf-standard: [a-2a, ua-1]` under `nmfs-sar-typst`. Note: use `[$...$]{alt="..."}` for inline/unnumbered math and `alt="..."` on display equations (`{#eq-id alt="..."}`) plus `fig-alt` on all figures and diagrams.
- **HTML (`axe-core`)**: Enable `axe: { standard: wcag21aa, best-practice: true }` under `nmfs-sar-html` or run `quarto call axe` from the terminal.

## Migrating from v1 (`nmfs-sar-pdf-typst`)

Existing documents using `format: nmfs-sar-pdf-typst` continue to work via the compatibility alias in `_extensions/noaa-afsc/nmfs-sar-pdf/`. To migrate fully to v2:

1. Update `_quarto.yml` to include `brand: _extensions/noaa-afsc/nmfs-sar/brand.yml` (and switch `format: html:` with `assets/sar_theme.scss` to `nmfs-sar-html: default`).
2. Update document format keys from `nmfs-sar-pdf-typst:` to `nmfs-sar-typst:` (and optionally replace `linenumbering:` with `line-numbers:`).
3. Update R plot and `gt` table fonts from `"Roboto"` to `"Source Sans 3"`.
4. Remove obsolete local copies of `assets/fonts/`, `assets/sar_theme.scss`, and `assets/22Fisheries SEA_T1 CornerTall.png` if no longer referenced directly.
