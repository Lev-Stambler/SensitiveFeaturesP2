//#import "@preview/defined:0.1.0": *
//#define[CONFIG_HTML](true)


#import "./commands/main_commands.typ": *
#import "./custom_commands.typ": *

#show: eqrules
#show: htmlrules

#set heading(numbering: "1.")

//#html.elem("link", attrs: (rel: "stylesheet", href: "styles.css"))[]
//
#h1([Feature Discovery from Axiomatic Principles])
By Lev Stambler  \
Email me at: levstamb\@umd.edu
#box(
  width: 100%,
  frameOriginal(
    div-wrap-style: "width: 100%;",
    grid(
      columns: (auto, auto),
      gutter: 10em,
      [University of Maryland
        #place(dy: -2em, dx: 9em, box(image("figs/umd.png"), width: 5em))
      ],
      [
        Neon Tetra LLC #place(dy: -2.2em, dx: 8em, box(image("figs/NeonTetraLLCLogo.png"), width: 4em, radius: 20%, clip: true))
        //  ],)
      ],
    ),
  ),
)


#h3([Abstract])
#TODO[Update! aa]
Mechanistic Interpretability aims to understand the inner-working of deep learning models in a way which is understandable to humans.
While much work has been done to automatically understand the internal structure and "thinking" of large language models, existing techniques can be finicky and ad-hoc.
Though sparse auto-encoders have been seeing increasing success, their formulation does not provide a formal insight to the underlying model, and improvements, such as cross-coders, come at an increase in computational cost and complexity.
In this work, we look at interventions as a _basis_ for mechanistic interpretability.
Rather than using interventions to confirm a feature's presence or discover neurons associated with circuits, we find features which correspond to a high intervention score and show these features to be interpretable.
Along the way, we are able to remove the sparsity assumption required for sparse-auto-encoders, though the discovered features end up being quite sparse.
We believe our findings to be a stepping stone to a more formalized mechanistic interpretability, based on interventions.


#h1([Outline for Lev])
+ Intro:
  - Talk about current methods and how SAEs are used today
  - Talk about current methods and how interventions are used today
  - Talk about how this work can lead to finding non-linear features as well
+ Define Intervention Scores:
  - Discuss the addition into activation stream for choice of mix
  - Discuss cosine similarity's use in literature (TODO: find the literature)
  - *Define* how we compute a feature's presence
    - Explain how the inner-product type things make sense relative to Anthropic's work + assuming most features are not very high overlap? Mention that we do not like the arbitrariness
+ Show how SAE features have above average TS
+ Describe our simple/ iterative algorithm for finding TS across layers
  - Mention how we find a set of features
  - Mention the "across" v.s. on current token
  - Consider the full dictionary approach but maybe not??? Current code is enough...
+ Conclusion/ future work
  - Talk about how this is a stepping stone to a more formalized mechanistic interpretability


#show link: underline

#include "sections/introduction.typ"
#include "sections/prelims.typ"
#include "sections/feats.typ"
#include "sections/alg.typ"
#include "sections/examples.typ"
#include "sections/evaluation.typ"


= Manually Exploring Features with High Intervention Scores


#html.elem("div", attrs: (style: "overflow: auto; max-width: 100%;"))[
  #html.elem("div", attrs: (style: "overflow: auto; width: max-content"))[
    #frameOriginal(bibliography("zot.bib", style: "american-physics-society"))
  ]
]

#show: appendix
#include "sections/app.typ"
