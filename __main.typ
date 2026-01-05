
#import "@preview/arkheion:0.1.0": arkheion, arkheion-appendices
#import "commands/main_commands.typ": *
#import "custom_commands.typ": *

#show: arkheion.with(
  title: "Strongly Intervening Vectors are Interpretable",
  authors: (
    (
      name: "Lev Stambler",
      email: "levstamb@umd.edu",
      affiliation: [
        //#set align(left)
        \
        //Joint Center for Quantum Information and Computer Science, University of Maryland \
        Department of Computer Science, University of Maryland \
        Neon Tetra LLC
      ],
      orcid: "0000-0000-0000-0000",
    ),
  ),
  // Insert your abstract after the colon, wrapped in brackets.
  // Example: `abstract: [This is my abstract...]`
  abstract: [
    #set align(left)
    Mechanistic Interpretability aims to understand the inner-working of deep learning models ina way which is understandable to humans.
    While much work has been done to automatically understand the internal structure and "thinking" of large language models, existing techniques can be finicky and ad-hoc.
    Though sparse auto-encoders have been seeing increasing success, their formulation does not provide a formal insight to the underlying model, and improvements, such as cross-coders, come at an increase in computational cost and complexity.
    In this work, we look at interventions as a _basis_ for mechanistic interpretability.
    Rather than using interventions to confirm a feature's presence or discover neurons associated with circuits, we find features which correspond to a high intervention score and show these features to be interpretable.
    Along the way, we are able to remove the sparsity assumption required for sparse-auto-encoders, though the discovered features end up being quite sparse.
    We believe our findings to be a stepping stone to a more formalized mechanistic interpretability, based on interventions.
  ],
  //keywords: ("First keyword", "Second keyword", "etc."),
  date: "May 21, 2025",
)

= Outline for Lev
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
#include "sections/evaluation.typ"

= Manually Exploring Features with High Intervention Scores


#bibliography("zot.bib", style: "american-physics-society")

