#let author-mark(author, muted-color: rgb("#44545F")) = {
  author.name
  if author.affiliations != () {
    h(1pt)
    text(fill: muted-color, weight: "regular")[#super[#author.affiliations.map(str).join(",")]]
  }
  if author.corresponding {
    h(1pt)
    text(fill: muted-color, weight: "regular")[#super[†]]
  }
}

#let build-running-header(
  nmfs-region: none,
  sar-year: none,
  common-name: none,
  genus-species: none,
  stock-name: none,
) = {
  let region-year = (nmfs-region, sar-year).filter(x => x != none and not empty(x))
  let line1 = if region-year.len() > 0 {
    [Marine Mammal Stock Assessment Report — #region-year.join([ ])]
  } else {
    [Marine Mammal Stock Assessment Report]
  }

  let has-common = common-name != none and not empty(common-name)
  let has-genus = genus-species != none and not empty(genus-species)
  let has-stock = stock-name != none and not empty(stock-name)

  let species-part = if has-common and has-genus {
    [#common-name (#emph[#genus-species])]
  } else if has-common {
    [#common-name]
  } else if has-genus {
    emph[#genus-species]
  } else {
    none
  }

  let line2 = if species-part != none and has-stock {
    [#species-part — #stock-name]
  } else if species-part != none {
    species-part
  } else if has-stock {
    [#stock-name]
  } else {
    none
  }

  if line2 != none {
    [#line1 #linebreak() #line2]
  } else {
    line1
  }
}

#let render-article-body(
  title: none,
  subtitle: none,
  authors: (),
  affiliations: (),
  keywords: (),
  keywords-title: "Keywords",
  date: none,
  publication-date: none,
  nmfs-region: none,
  sar-year: none,
  common-name: none,
  genus-species: none,
  stock-name: none,
  sar-corner-logo: none,
  show-cover-logo: true,
  abstract-title: none,
  abstract: none,
  thanks: none,
  lang: "en",
  region: none,
  font: none,
  fontsize: 11pt,
  title-size: 1.75em,
  subtitle-size: 1.1em,
  heading-family: ("Source Sans 3",),
  heading-weight: 600,
  heading-style: "normal",
  heading-color: rgb("#003087"),
  heading-line-height: none,
  body-color: rgb("#181818"),
  caption-color: rgb("#00559B"),
  color-captions: true,
  muted-color: rgb("#44545F"),
  accent-link-color: rgb("#056FB7"),
  rule-color: rgb("#CBCFD1"),
  line-numbers: false,
  line-number-step: 1,
  line-number-scope: "document",
  line-number-color: rgb("#44545F"),
  mathfont: "New Computer Modern Math",
  codefont: none,
  sectionnumbering: none,
  linkcolor: none,
  citecolor: none,
  filecolor: none,
  toc: false,
  toc_title: none,
  toc_depth: none,
  toc_indent: 1.5em,
  lof: false,
  lof-title: none,
  lot: false,
  lot-title: none,
  doc: none,
) = {
  let running-header = build-running-header(
    nmfs-region: nmfs-region,
    sar-year: sar-year,
    common-name: common-name,
    genus-species: genus-species,
    stock-name: stock-name,
  )

  set page(
    numbering: "1",
    header: context {
      if counter(page).get().at(0) > 1 {
        align(right + horizon)[
          #set text(
            size: 8.5pt,
            fill: muted-color,
            ..if heading-family != none { (font: heading-family) } else { (:) },
          )
          #set par(leading: 0.55em, justify: false)
          #running-header
        ]
      }
    },
    footer: context [
      #set text(
        size: 8.5pt,
        fill: muted-color,
        number-width: "tabular",
        ..if heading-family != none { (font: heading-family) } else { (:) },
      )
      #h(1fr)
      Page #counter(page).display("1 of 1", both: true)
    ],
    background: context {
      if show-cover-logo and sar-corner-logo != none and counter(page).get().at(0) == 1 {
        align(left + top)[
          #image(sar-corner-logo, width: 20%, alt: "NOAA Fisheries")
        ]
      }
    },
  )

  set figure(gap: 1.05em)
  show figure.caption: it => align(
    left,
    block(width: 100%)[
      #let caption-body-color = if color-captions { caption-color } else { muted-color }
      #text(
        size: fontsize * 0.9,
        fill: caption-body-color,
        ..if heading-family != none { (font: heading-family) } else { (:) },
      )[
        #text(fill: caption-color)[
          #strong[
            #it.supplement #context it.counter.display(it.numbering)#it.separator
          ]
        ]
        #it.body
      ]
    ],
  )
  // Symmetric vertical spacing around the whole figure/table float.
  show figure: it => block(above: 2em, below: 2em, it)

  set text(
    lang: lang,
    size: fontsize,
    fill: body-color,
    ..if region != none { (region: region) } else { (:) },
  )
  set text(font: font) if font != none
  show math.equation: set text(font: mathfont) if mathfont != none
  show raw: set text(font: codefont) if codefont != none
  set heading(numbering: sectionnumbering)

  // Restore scholarly heading scale and spacing while preserving PDF/UA-1
  // heading tags and PDF bookmarks.
  // Pandoc shifts Markdown headings by -1 for Typst (`##` -> level 1, `###` -> level 2, `####` -> level 3).
  show heading: set par(justify: false)
  show heading.where(level: 1): set text(size: fontsize * 1.25)
  show heading.where(level: 1): set block(above: 1.6em, below: 0.7em)
  show heading.where(level: 2): set text(size: fontsize * 1.08)
  show heading.where(level: 2): set block(above: 1.35em, below: 0.6em)
  show heading.where(level: 3): set text(size: fontsize * 1.0, weight: 500, style: "italic")
  show heading.where(level: 3): set block(above: 1.15em, below: 0.5em)

  // Style Typst's semantic `title` element for PDF/UA-1 <Title> tagging.
  show std.title: it => {
    set par(leading: 0.45em, justify: false)
    set text(font: heading-family) if heading-family != none
    set text(size: fontsize)
    set text(weight: heading-weight)
    set text(style: heading-style) if heading-style != "normal"
    set text(fill: heading-color) if heading-color != black
    text(size: title-size, tracking: -0.015em, it.body)
  }

  show link: set text(fill: rgb(content-to-string(linkcolor))) if linkcolor != none
  show ref: set text(fill: rgb(content-to-string(citecolor))) if citecolor != none
  // Underline external URL/mailto links so links are distinguishable without
  // relying on color alone (WCAG 1.4.1).
  show link: this => {
    if filecolor != none and type(this.dest) == label {
      text(this, fill: rgb(content-to-string(filecolor)))
    } else if type(this.dest) == str {
      underline(offset: 2pt, stroke: 0.5pt, this)
    } else {
      text(this)
    }
  }

  let has-cover = (
    title != none or authors != () or date != none or publication-date != none or abstract != none or keywords != ()
  )

  if has-cover {
    // Clear the upper-left NOAA Fisheries corner graphic on page 1 while keeping
    // the exact title, subtitle, and author-block structure of jml-preprint.
    let cover-left-inset = if show-cover-logo and sar-corner-logo != none { 2.5em } else { 0em }
    let cover-top-inset = if show-cover-logo and sar-corner-logo != none { 2.5em } else { 0em }

    block(width: 100%, inset: (left: cover-left-inset, top: cover-top-inset, bottom: 0em))[
      #set par(justify: false)

      #if nmfs-region != none or sar-year != none or stock-name != none {
        let cover-eyebrow-parts = (
          "Marine Mammal Stock Assessment Report",
          ..(
            if nmfs-region != none or sar-year != none {
              ((nmfs-region, sar-year).filter(x => x != none and not empty(x)).join(" "),)
            } else { () }
          ),
        )
        block(width: 100%, above: 0em, below: 0.75em)[
          #set text(
            size: fontsize * 0.85,
            weight: 600,
            fill: caption-color,
            ..if heading-family != none { (font: heading-family) } else { (:) },
          )
          #cover-eyebrow-parts.join(" — ")#if stock-name != none and not empty(stock-name) [ · #stock-name]
        ]
      }

      #if title != none {
        align(left, block(width: 100%, above: 0em, below: 1em)[
          #std.title[#title #if thanks != none {
              footnote(thanks, numbering: "*")
              counter(footnote).update(n => n - 1)
            }]
          #(
            if subtitle != none {
              block(above: 1em, below: 0em)[
                #set par(leading: 0.6em)
                #set text(font: heading-family) if heading-family != none
                #text(size: subtitle-size, weight: "regular", fill: muted-color)[#subtitle]
              ]
            }
          )
        ])
      }

      #if authors != () or date != none or publication-date != none {
        block(
          width: 100%,
          above: 0em,
          below: 0em,
          stroke: (top: 0.5pt + rule-color, bottom: 0.5pt + rule-color),
          inset: (y: 1.05em),
        )[
          #if authors != () {
            block(width: 100%, above: 0em, below: 1.05em)[
              #set par(leading: 0.65em)
              #text(size: fontsize * 1.0, weight: 700)[
                #for (index, author) in authors.enumerate() {
                  if index > 0 {
                    if index == authors.len() - 1 {
                      if authors.len() >= 3 [, and ] else [ and ]
                    } else [, ]
                  }
                  author-mark(author, muted-color: muted-color)
                }
              ]
            ]

            if affiliations != () {
              block(width: 100%, above: 0em, below: 1em)[
                #set text(size: fontsize * 0.88, fill: muted-color)
                #set par(leading: 0.65em)
                #grid(
                  columns: (auto, 1fr),
                  column-gutter: 0.35em,
                  row-gutter: 0.85em,
                  ..affiliations
                    .map(affiliation => (
                      text(fill: accent-link-color, weight: "bold")[#super[#affiliation.number]],
                      affiliation.text,
                    ))
                    .flatten(),
                )
              ]
            }

            let corresponding-authors = authors.filter(
              author => author.corresponding and not empty(author.email),
            )
            if corresponding-authors.len() > 0 {
              block(width: 100%, above: 0em, below: 0.85em)[
                #set text(size: fontsize * 0.88, style: "italic", fill: muted-color)
                #set par(leading: 0.6em)
                #show link: set text(fill: muted-color)
                #super[†] Corresponding author:
                #for (index, author) in corresponding-authors.enumerate() {
                  if index > 0 [, ]
                  link("mailto:" + content-to-string(author.email))[#author.email]
                }
              ]
            }
          }

          #if publication-date != none or date != none {
            align(right)[
              #set text(size: fontsize * 0.88, fill: muted-color)
              #set par(leading: 0.6em)
              #if publication-date != none [Published: #publication-date]
              #if publication-date != none and date != none [#linebreak()]
              #if date != none [Document rendered: #date]
            ]
          }
        ]
      }

      #if abstract != none {
        block(width: 100%, above: 1.25em, below: 0em)[
          #block(above: 0em, below: 0.9em)[
            #text(
              size: fontsize * 0.95,
              weight: 600,
              fill: heading-color,
              ..if heading-family != none { (font: heading-family) } else { (:) },
            )[#abstract-title]
          ]
          #set par(justify: true)
          #set text(size: fontsize * 0.92)
          #abstract
        ]
      }

      #if keywords != () {
        block(width: 100%, above: if abstract != none { 0.85em } else { 1.25em }, below: 0em)[
          #set text(size: fontsize * 0.88, fill: muted-color)
          #set par(leading: 0.6em, justify: false)
          #text(
            weight: 600,
            fill: heading-color,
            ..if heading-family != none { (font: heading-family) } else { (:) },
          )[#keywords-title:]
          #h(0.35em)
          #keywords.join(", ")
        ]
      }
    ]

    place(bottom)[
      #block(width: 100%, inset: (left: cover-left-inset))[
        #set text(
          size: fontsize * 0.82,
          fill: muted-color,
          ..if heading-family != none { (font: heading-family) } else { (:) },
        )
        #set par(leading: 0.6em, justify: false)
        This marine mammal stock assessment report was produced from a reproducible workflow.
      ]
    ]

    pagebreak()
  }

  if toc {
    let outline-title = if toc_title == none { auto } else { toc_title }
    block(above: 0em, below: 2em)[
      #outline(title: outline-title, depth: toc_depth, indent: toc_indent)
    ]
  }

  if lof {
    block(above: 0em, below: 2em)[
      #outline(title: lof-title, target: figure.where(kind: "quarto-float-fig"))
    ]
  }

  if lot {
    block(above: 0em, below: 2em)[
      #outline(title: lot-title, target: figure.where(kind: "quarto-float-tbl"))
    ]
  }

  if toc or lof or lot {
    pagebreak()
  }

  // Flush-left block paragraphs for federal SAR reports.
  set par(first-line-indent: 0pt)
  show figure.caption: set par(first-line-indent: 0pt)
  show table: set par(first-line-indent: 0pt, justify: false)
  show footnote.entry: set par(first-line-indent: 0pt)

  // Booktabs-style table typography and rules: size from `fontsize` rather than
  // `em` so nested `gt` font-size rules do not compound.
  show table: set text(
    size: fontsize * 0.85,
    number-width: "tabular",
    ..if heading-family != none { (font: heading-family) } else { (:) },
  )
  show table.header: set text(fill: caption-color, weight: "bold")
  show table.cell.where(y: 0): set text(fill: caption-color, weight: "bold")
  set table.hline(stroke: 0.6pt + muted-color)
  show table: it => block(
    stroke: (top: 1.1pt + heading-color, bottom: 1.1pt + heading-color),
    inset: (y: 0.6pt),
    it,
  )

  if line-numbers {
    let step = calc.max(1, line-number-step)
    let ln-numbering = n => if calc.rem(n, step) == 0 {
      text(
        size: fontsize * 0.75,
        fill: line-number-color,
        weight: "regular",
        style: "normal",
        number-width: "tabular",
        ..if heading-family != none { (font: heading-family) } else { (:) },
      )[#n]
    }
    set par.line(
      numbering: ln-numbering,
      // Use an absolute clearance derived from body fontsize so line numbers
      // align vertically across headings, body paragraphs, and captions.
      number-clearance: fontsize * 1.2,
      numbering-scope: line-number-scope,
    )
    // Suppress line numbers inside figure bodies (images, tables) and footnotes,
    // while keeping figure and table captions numbered for review references.
    show figure: set par.line(numbering: none)
    show figure.caption: set par.line(numbering: ln-numbering)
    show table: set par.line(numbering: none)
    show footnote.entry: set par.line(numbering: none)
    doc
  } else {
    doc
  }
}

#let article(
  title: none,
  subtitle: none,
  description: none,
  authors: (),
  affiliations: (),
  keywords: (),
  keywords-title: "Keywords",
  date: none,
  publication-date: none,
  nmfs-region: none,
  sar-year: none,
  common-name: none,
  genus-species: none,
  stock-name: none,
  sar-corner-logo: none,
  show-cover-logo: true,
  abstract-title: none,
  abstract: none,
  thanks: none,
  cols: 1,
  lang: "en",
  region: none,
  font: none,
  fontsize: 11pt,
  title-size: 1.75em,
  subtitle-size: 1.1em,
  heading-family: ("Source Sans 3",),
  heading-weight: 600,
  heading-style: "normal",
  heading-color: rgb("#003087"),
  heading-line-height: none,
  body-color: rgb("#181818"),
  caption-color: rgb("#00559B"),
  color-captions: true,
  muted-color: rgb("#44545F"),
  accent-link-color: rgb("#056FB7"),
  rule-color: rgb("#CBCFD1"),
  line-numbers: false,
  line-number-step: 1,
  line-number-scope: "document",
  line-number-color: rgb("#44545F"),
  mathfont: "New Computer Modern Math",
  codefont: none,
  linestretch: none,
  sectionnumbering: none,
  linkcolor: none,
  citecolor: none,
  filecolor: none,
  toc: false,
  toc_title: none,
  toc_depth: none,
  toc_indent: 1.5em,
  lof: false,
  lof-title: none,
  lot: false,
  lot-title: none,
  doc,
) = {
  // Normalize BCP 47 language tags (e.g., "en-GB" -> lang: "en", region: "GB")
  let lang-parts = if type(lang) == str { lang.split("-") } else { () }
  let resolved-lang = if lang-parts.len() >= 1 { lang-parts.at(0) } else { lang }
  let resolved-region = if region != none {
    region
  } else if lang-parts.len() >= 2 {
    lang-parts.at(1)
  } else if resolved-lang == "en" {
    "US"
  } else {
    none
  }

  set document(title: title, keywords: keywords)
  set document(description: description) if description != none
  set document(
    author: authors.map(author => content-to-string(author.name)),
  ) if authors != ()
  set par(justify: true)

  let render-body = () => render-article-body(
    title: title,
    subtitle: subtitle,
    authors: authors,
    affiliations: affiliations,
    keywords: keywords,
    keywords-title: keywords-title,
    date: date,
    publication-date: publication-date,
    nmfs-region: nmfs-region,
    sar-year: sar-year,
    common-name: common-name,
    genus-species: genus-species,
    stock-name: stock-name,
    sar-corner-logo: sar-corner-logo,
    show-cover-logo: show-cover-logo,
    abstract-title: abstract-title,
    abstract: abstract,
    thanks: thanks,
    lang: resolved-lang,
    region: resolved-region,
    font: font,
    fontsize: fontsize,
    title-size: title-size,
    subtitle-size: subtitle-size,
    heading-family: heading-family,
    heading-weight: heading-weight,
    heading-style: heading-style,
    heading-color: heading-color,
    heading-line-height: heading-line-height,
    body-color: body-color,
    caption-color: caption-color,
    color-captions: color-captions,
    muted-color: muted-color,
    accent-link-color: accent-link-color,
    rule-color: rule-color,
    line-numbers: line-numbers,
    line-number-step: line-number-step,
    line-number-scope: line-number-scope,
    line-number-color: line-number-color,
    mathfont: mathfont,
    codefont: codefont,
    sectionnumbering: sectionnumbering,
    linkcolor: linkcolor,
    citecolor: citecolor,
    filecolor: filecolor,
    toc: toc,
    toc_title: toc_title,
    toc_depth: toc_depth,
    toc_indent: toc_indent,
    lof: lof,
    lof-title: lof-title,
    lot: lot,
    lot-title: lot-title,
    doc: doc,
  )

  if linestretch != none {
    set par(leading: linestretch * 0.65em)
    render-body()
  } else {
    render-body()
  }
}

#set table(inset: (x: 7pt, y: 4.5pt), stroke: none)
