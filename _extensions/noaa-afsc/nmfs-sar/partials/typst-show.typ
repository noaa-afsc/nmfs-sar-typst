#show: doc => article(
$if(title)$
  title: [$title$],
$endif$
$if(subtitle)$
  subtitle: [$subtitle$],
$endif$
$if(description)$
  description: [$description$],
$endif$
$if(by-author)$
  authors: (
$for(by-author)$
$if(it.name.literal)$
    (
      name: [$it.name.literal$],
      affiliations: ($for(it.affiliations)$$it.number$,$endfor$),
      email: [$it.email$],
      corresponding: $if(it.attributes.corresponding)$true$else$false$endif$,
    ),
$endif$
$endfor$
  ),
$endif$
$if(by-affiliation)$
  affiliations: (
$for(by-affiliation)$
    (
      number: $it.number$,
      text: [$if(it.department)$$it.department$, $endif$$if(it.group)$$it.group$, $endif$$it.name$$if(it.address)$, $it.address$$endif$$if(it.city)$, $it.city$$endif$$if(it.region)$, $it.region$$elseif(it.state)$, $it.state$$endif$$if(it.postal-code)$ $it.postal-code$$endif$$if(it.country)$, $it.country$$endif$],
    ),
$endfor$
  ),
$endif$
$if(nmfs-region)$
  nmfs-region: [$nmfs-region$],
$endif$
$if(sar-year)$
  sar-year: [$sar-year$],
$endif$
$if(common-name)$
  common-name: [$common-name$],
$endif$
$if(genus-species)$
  genus-species: [$genus-species$],
$endif$
$if(stock-name)$
  stock-name: [$stock-name$],
$endif$
$if(publication-date-formatted)$
  publication-date: [$publication-date-formatted$],
$elseif(publication-date)$
  publication-date: [$publication-date$],
$endif$
$if(sar-corner-logo)$
  sar-corner-logo: "$sar-corner-logo$",
$endif$
  show-cover-logo: $if(show-cover-logo)$true$else$false$endif$,
$if(date)$
  date: [$date$],
$endif$
$if(lang)$
  lang: "$lang$",
$endif$
$if(region)$
  region: "$region$",
$endif$
$if(abstract)$
  abstract: [$abstract$],
  abstract-title: "$labels.abstract$",
$endif$
$if(mainfont)$
  font: ("$mainfont$",),
$elseif(brand.typography.base.family)$
  font: $brand.typography.base.family$,
$endif$
$if(fontsize)$
  fontsize: $fontsize$,
$elseif(brand.typography.base.size)$
  fontsize: $brand.typography.base.size$,
$endif$
$if(title)$
$if(brand.typography.headings.family)$
  heading-family: $brand.typography.headings.family$,
$elseif(mainfont)$
  heading-family: ("$mainfont$",),
$endif$
$if(brand.typography.headings.weight)$
  heading-weight: $brand.typography.headings.weight$,
$endif$
$if(brand.typography.headings.style)$
  heading-style: "$brand.typography.headings.style$",
$endif$
$if(brand.typography.headings.color)$
  heading-color: $brand.typography.headings.color$,
$endif$
$if(brand.typography.headings.line-height)$
  heading-line-height: $brand.typography.headings.line-height$,
$endif$
$endif$
$if(brand)$
  body-color: brand-color.at("body-text", default: rgb("#181818")),
  caption-color: brand-color.at("caption", default: rgb("#00559B")),
  muted-color: brand-color.at("muted", default: rgb("#44545F")),
  accent-link-color: brand-color.at("link", default: rgb("#056FB7")),
  rule-color: brand-color.at("rule", default: rgb("#CBCFD1")),
  line-number-color: brand-color.at("muted", default: rgb("#44545F")),
$endif$
  color-captions: $if(color-captions)$true$else$false$endif$,
$if(line-numbers)$
  line-numbers: true,
$elseif(linenumbering)$
  line-numbers: $linenumbering$,
$endif$
$if(line-number-step)$
  line-number-step: $line-number-step$,
$endif$
$if(line-number-scope)$
  line-number-scope: "$line-number-scope$",
$endif$
$if(section-numbering)$
  sectionnumbering: "$section-numbering$",
$endif$
$if(mathfont)$
  mathfont: ($for(mathfont)$"$mathfont$",$endfor$),
$endif$
$if(codefont)$
  codefont: ($for(codefont)$"$codefont$",$endfor$),
$elseif(brand.typography.monospace.family)$
  codefont: $brand.typography.monospace.family$,
$endif$
$if(linestretch)$
  linestretch: $linestretch$,
$endif$
$if(thanks)$
  thanks: [$thanks$],
$endif$
$if(linkcolor)$
  linkcolor: [$linkcolor$],
$endif$
$if(citecolor)$
  citecolor: [$citecolor$],
$endif$
$if(filecolor)$
  filecolor: [$filecolor$],
$endif$
$if(keywords)$
  keywords: ($for(keywords)$"$keywords$",$endfor$),
  keywords-title: "$if(labels.keywords)$$labels.keywords$$else$Keywords$endif$",
$endif$
$if(toc)$
  toc: $toc$,
$endif$
$if(toc-title)$
  toc_title: [$toc-title$],
$endif$
$if(toc-indent)$
  toc_indent: $toc-indent$,
$endif$
  toc_depth: $toc-depth$,
$if(lof)$
  lof: true,
  lof-title: [$if(crossref.lof-title)$$crossref.lof-title$$else$$quarto.language.crossref-lof-title$$endif$],
$endif$
$if(lot)$
  lot: true,
  lot-title: [$if(crossref.lot-title)$$crossref.lot-title$$else$$quarto.language.crossref-lot-title$$endif$],
$endif$
  doc,
)
