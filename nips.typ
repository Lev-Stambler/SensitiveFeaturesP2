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
                Discovering monosemantic features in language models is a key challenge in mechanistic interpretability.
        Existing methods like sparse autoencoders (SAEs) rely on strong assumptions—particularly sparsity and the linear representation hypothesis—that may not capture how features are actually encoded in neural networks
        We propose an alternative method for discovering features based off of a causal sensitivity score inspired by the notion of sensitivity analysis.
        We introduce two key principles--(1) the _sensitivity axiom_ and (2) the _relative norm hypothesis_--and show how they naturally lead to a method for discovering features in language models.
        This formulation naturally accounts for the effects of layer normalization and attention mechanisms in modern architectures, while explaining feature sparsity without requiring it as an assumption.

        We then demonstrate our method on the Pythia-70M model, showing that it can discover features which are interpretable and have a high sensitivity scores.
        We compare our method to existing SAE methods, showing that (1) SAEs already discover "sensitive" features and (2) our method can discover features that are more interpretable on average than those discovered by SAEs.
        However, our approach currently faces limitations: sequential rather than parallel discovery, computational inefficiency at scale, and an intriguing tendency to find "feature removal" directions that we address but don't fully understand.

        This work demonstrates that mechanistic interpretability need not be wedded to the linear representation hypothesis and that intervention-based approaches offer a promising path toward more principled feature discovery. Our results suggest that the field may benefit from exploring diverse theoretical foundations beyond current dominant paradigms.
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
