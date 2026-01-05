#import "../commands/main_commands.typ": *
#import "../custom_commands.typ": *



= Introduction
Mechanistic interpretability aims to understand the inner workings of deep learning models @Gao2024Scaling @bereska2024mechanistic @cunningham2023sparse @conmy2023towards.
Two main approaches have emerged: circuit analysis and sparse autoencoders.

Circuit analysis @hsuEfficientAutomatedCircuit2025 @lieberumDoesCircuitAnalysis2023a @geigerCausalAbstractionTheoretical2025 identifies computational circuits underlying specific behaviors, but provides task-specific rather than global understanding of the model.

Sparse autoencoders (SAEs) @ranzato2007sparse @ng2011sparse @cunningham2023sparse discover features in model activations.
SAEs have been remarkably successful, but rely on specific assumptions:
- A sparsity prior that may not hold for all model components
- Reconstruction-based training, which may not directly optimize for interpretability
Our work explores an alternative based on intervention sensitivity, complementing rather than replacing SAE-based approaches.
// See https://transformer-circuits.pub/2025/attribution-graphs/methods.html#limitations-abstraction-level


== Our Contributions
We propose an intervention-based approach to feature discovery with a new metric: the _sensitivity score_, which measures how much a feature direction changes downstream activations.

Our key assumptions are:
+ _Sensitivity axiom_: Features influence the model's internal activations in a predictable way.
+ _Cosine-based feature weights_: Feature presence is measured by cosine similarity to activations.

The second assumption builds on the linear representation hypothesis @park2023linear @kim2018interpretability @arora2016latent, using cosine similarity rather than inner products. This choice is natural for models with layer normalization, where relative magnitudes are more meaningful than absolute values.

Our greedy, sequential algorithm relates to matching pursuit @mallat1993matching and other sparse dictionary learning methods, but optimizes for downstream sensitivity rather than reconstruction. We present preliminary results on Pythia-70M @biderman2023pythia.

The paper proceeds as follows: #ref(<sec:prelims>) introduces notation. #ref(<sec:axiom>) presents our framework. #ref(<sec:alg>) describes the algorithm. #ref(<sec:found>) evaluates on Pythia-70M. #ref(<sec:comp>) compares to SAEs.

//In #ref(<sec:prelims>), we go over some basic notation and preliminaries in defining "layer-by-layer" language models (a super-set of transformers).
//In #ref(<sec:axiom>), we provide our axiomatic description of mechanistic interpretability as well as how we define "interpretable" vectors.
//We then go over our feature discovery algorithm#footnote([
//  Given its lack of provable results, our "algorithm" is technically a heuristic and not an algorithm: we use the term "algorithm" more colloquially.
//]) in #ref(<sec:alg>).
//Next in #ref(<sec:found>), we provide a concrete instantiation of our algorithm as well as highlight some of the features that our algorithm discovers.
//Finally, in #ref(<sec:comp>), we compare our ME algorithm as compared to that of sparse auto-encoders when applied to the Pythia-70M model; along the way, we provide a simple faithfulness test to evaluate the interpretability of the features we find.
//


== Limitations
_Scale:_ We evaluate only on Pythia-70M. Feature discovery is sequential (vs. parallel for SAEs), limiting scale comparisons. The similarity penalties in our sequential approach may introduce order-dependent biases.

_Negative features:_ Some discovered features are "removal" directions, interpretable only when negated (Section 5.1). Testing both directions doubles cost and suggests our formulation is incomplete.

_Evaluation:_ Hyperparameters like $alpha in [0, 2/3]$ are empirically chosen. Our faithfulness test uses LLM-generated cases, introducing potential circularity.

_Deployment:_ Unlike SAEs, our method doesn't provide drop-in replacements for activations, limiting applications like steering or patching.


//Our method is still in its early stages of development and has many limitations in its current form.
//Firstly, unlike sparse autoencoders, our heuristic algorithm identifies features sequentially and does not provide a straightforward method for substituting the original model with a mechanistic drop-in replacement.
//Our feature discovery method also runs into a problem where it discovers a way to _remove_ a feature instead of disocvering a feature: we provide an examplanation of and simple solution to this problem in #ref(<subsec:remove-feature>), but we feel as though our solution is not yet satisfactory.
//Though we include preliminary faithfulness comparisons to sparse auto-encoders, our method does not yet have a full evaluation suite (i.e. on the Mechnasitic Interpretability Benchmark @mueller2025mib) for the effectiveness of our method.
//Moreover, we do not yet have a way of determining a "feature cutoff" for our method, i.e. how much of a feature's presence is required for it to be considered there #TODO[weird writing].
//Finally, we note that just as with SAEs, discovers some features which are not very interpretable.



//= Introduction
//
//A recent line of work has shown that simple Fourier feature mappings can enable multi-layer perceptrons (MLPs) to learn high-frequency functions, overcoming a fundamental limitation of these networks known as "spectral bias."
//This has led to state-of-the-art results in a variety of applications, including novel view synthesis, 3D object representation, and reinforcement learning.
//In this paper, we explore the mechanisms by which Fourier features enable these performance gains. We provide a detailed analysis of the learned representations, and we show that the network learns to use different frequencies to represent different aspects of the input data.
//
//
//== Overview

//== Related Works
//
//+ *Positional Encoding in Transformers:* @vaswaniAttentionAllYou2023 and RoPE encodings?
//+ *NeRF and Fourier Features:* @tancik2020fourier, @pmlr-v97-rahaman19a, @NEURIPS2018_5a4be1fa
//+ *Mechanistic Interpretability:* @geigerCausalAbstractionTheoretical2025, @lieberumDoesCircuitAnalysis2023a, @hsuEfficientAutomatedCircuit2025
