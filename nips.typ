#import "@preview/defined:0.1.0": *
#import "./commands/main_commands.typ": *
#import "./custom_commands.typ": *
#import "@preview/bloated-neurips:0.7.0": neurips2025


#if ishtml {
  [Change to NO HTML MOde]
} else {
  [
    #let authors = ("Lev Stambler",)
    #let affls = "University of Maryland, Neon Tetra LLC"

    #show: neurips2025.with(
      title: [Feature Discovery from Axiomatic Principles],
      authors: (authors, affls),
      keywords: ("Machine Learning", "NeurIPS"),
      abstract: [
        Sparse autoencoders (SAEs), the dominant approach for finding interpretable features in language models, rely on strong assumptions—sparsity and the linear representation hypothesis—that may not reflect how features are actually encoded.
        We propose an alternative based on a causal sensitivity score.
        Our two key principles are (1) the _sensitivity axiom_: features should influence downstream activations, and (2) the _relative norm hypothesis_: feature presence is measured by cosine similarity rather than inner products.
        This formulation naturally accounts for layer normalization while explaining feature sparsity without assuming it.

        On Pythia-70M, we find interpretable features with high sensitivity scores.
        Comparing to SAEs, we show that (1) SAE features are also "sensitive" under our metric, and (2) our features are more interpretable on average.
        Current limitations include sequential discovery (vs. parallel for SAEs), computational cost, and a tendency to find "feature removal" directions.

        This work shows that intervention-based approaches offer a viable alternative to the linear representation hypothesis for feature discovery.
      ],
      bibliography: bibliography(
        "zot.bib",
        style: "association-for-computing-machinery",
      ),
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
  ]
}
