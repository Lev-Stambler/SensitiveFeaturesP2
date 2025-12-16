

#import "@preview/defined:0.1.0": *
#import "./commands/main_commands.typ": *
#import "./custom_commands.typ": *
#import "@preview/bloated-neurips:0.7.0": neurips2025

#let is-html = state("is-html", true)


#let authors = ["Lev Stambler"]
#let affls = ["University of Maryland, Neon Tetra LLC"]

#show: neurips2025.with(
  title: [Formatting Instructions For NeurIPS 2025],
  authors: (authors, affls),
  keywords: ("Machine Learning", "NeurIPS"),
  abstract: [
    The abstract paragraph should be indented ½ inch (3 picas) on both the
    left- and right-hand margins. Use 10 point type, with a vertical spacing
    (leading) of 11 points. The word *Abstract* must be centered, bold, and in
    point size 12. Two line spaces precede the abstract. The abstract must be
    limited to one paragraph.
  ],
  bibliography: bibliography("zot.bib"),
  appendix: [
    #include "sections/app.typ"
    #include "checklist.typ"
  ],
  accepted: false,
)

#include "sections/introduction.typ"
#include "sections/prelims.typ"
#include "sections/feats.typ"
#include "sections/alg.typ"
#include "sections/examples.typ"
#include "sections/evaluation.typ"

#lorem(42)
