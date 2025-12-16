#import "../commands/main_commands.typ": *
#import "../custom_commands.typ": *



= Introduction
Mechanistic Interpretability is a rapidly growing field which aims to understand the inner workings of massive deep learning models--now pervasive in human life.
The field has seen a variety of approaches emerge, from circuit analysis to sparse auto-encoders, each with its own strengths and weaknesses @Gao2024Scaling @bereska2024mechanistic @cunningham2023sparse @conmy2023towards.

Circuit analysis, @hsuEfficientAutomatedCircuit2025 @lieberumDoesCircuitAnalysis2023a @geigerCausalAbstractionTheoretical2025, has been a popular approach to understanding the inner workings of large language models (LLMs).
Specifically, it aims to identify and analyze the circuits that underlie the model's behavior for _a given task_.
However, this approach does not aim to provide a "global" understanding of the model, as the aim is to understand the model's behavior for a specific task, rather than the model's overall structure #footnote[
  No matter how well a circuit is understood for a given input, it does not necessarily provide insight into the model's overall structure or how it processes other inputs.
].

On the other hand, sparse auto-encoders (SAEs) @ranzato2007sparse @ng2011sparse @cunningham2023sparse, have been used to discover features in the model's activations that are useful for a variety of tasks.
Though showing promise, these methods have several limitations.
Specifically, they require a sparsity assumption, which is not always valid, and they can be finicky and ad-hoc, with new and more complex techniques such as transcoders and feature splitting.
Moreover, we note that these methods do not provide a formal insight into the underlying model, as they are based on heuristics and more deep-learning techniques!
Also, as pointed out by Peng et al. @Peng2025Use, SAEs tend to underperform when acting on known concepts, suggesting that they may not be a universal solution for mechanistic interpretability.
// See https://transformer-circuits.pub/2025/attribution-graphs/methods.html#limitations-abstraction-level


== Our Contributions
In this work, we propose a new approach to global feature discovery for large language models, based on interventions, aiming to unify the strengths of circuit analysis and sparse auto-encoders.
We define a new metric, the _sensitivity score_, which quantifies the degree to which a feature changes the model's output when intervened upon.

We then provide a somewhat rigorous statement of our assumptions, and show how these assumptions naturally lead to a simple algorithm for discovering features with high intervention scores.
Though most of our assumptions are not new, we believe that our formal statement of these assumptions is novel and provides a solid foundation for future work in mechanistic interpretability.
Our (non-trivial) assumptions are as follows:

+ Some measure of "sensitivity" characterizes each feature: i.e. a varying a feature's value will change the model's internal activations or output in a predictable way
+ The presence of a feature, represented as a vector $s$, can be quantified by the cosine similarity between the feature and the model's internal activations.

We note that the second axiom is _distinctly not the linear representation hypothesis_ (as in @park2023linear @kim2018interpretability @arora2016latent @cunningham2023sparse), which assumes that features can be represented as linear functionals on the model's activation stream.
Instead, we assume that features are "relatively" important based on norms and thus are calculated via cosine similarity to the activation stream.

Next, we provide a heuristic algorithm, based on gradient descent, for discovering features with high intervention scores, justifying our algorithmic choices from our assumptions.
Lastly, we show that our algorithm is able to discover features with high sensitivity scores, and that these features are interpretable.
We focus on the Pythia 70 million parameter model as in Cunningham et al.'s work @biderman2023pythia @cunningham2023sparse.

The rest of this paper is organized as follows: #ref(<sec:prelims>) introduces notation for layer-wise language models. #ref(<sec:axiom>) presents our axiomatic framework. #ref(<sec:alg>) describes our feature discovery algorithm. #ref(<sec:found>) evaluates our method on Pythia-70M, and #ref(<sec:comp>) compares to SAEs.

//In #ref(<sec:prelims>), we go over some basic notation and preliminaries in defining "layer-by-layer" language models (a super-set of transformers).
//In #ref(<sec:axiom>), we provide our axiomatic description of mechanistic interpretability as well as how we define "interpretable" vectors.
//We then go over our feature discovery algorithm#footnote([
//  Given its lack of provable results, our "algorithm" is technically a heuristic and not an algorithm: we use the term "algorithm" more colloquially.
//]) in #ref(<sec:alg>).
//Next in #ref(<sec:found>), we provide a concrete instantiation of our algorithm as well as highlight some of the features that our algorithm discovers.
//Finally, in #ref(<sec:comp>), we compare our ME algorithm as compared to that of sparse auto-encoders when applied to the Pythia-70M model; along the way, we provide a simple faithfulness test to evaluate the interpretability of the features we find.
//


== Limitations
Our method is still in its nascent stages of development and has several important limitations.

_Scale and Computational Constraints:_ We only evaluate on Pythia-70M due to computational limitations.
More critically, our feature discovery is sequential as compared to SAEs which can discover thousands in parallel, limiting comprehensive comparisons at scale#footnote[
  In part, this is due to the authors' computational resources, as we believe that our method can be parallelized to discover features in parallel, but we have not yet implemented this.
].
Moreover, our sequential approach uses "similarity penalties" which may create order-dependent biases and miss important feature interactions. 

_The Negative Feature Problem:_ As discussed in Section 5.1, some of our discovered features are actually "feature removal" directions that become interpretable only when negated.
While we currently test both directions (positive and negated), this doubles computational cost and suggests our formulation misses something fundamental about how features are encoded in activation space.

_Theoretical and Evaluation Gaps:_ Our hyperparameter choices (e.g., $alpha in [0, 2/3]$) are empirically rather than theoretically motivated.
Our faithfulness evaluation using GPT-4o-mini generated test cases introduces potential circularity, and we lack systematic methods for determining feature activation thresholds.

_Practical Deployment:_ Unlike SAEs, our method doesn't provide a drop-in replacement for model activations, limiting applications like model steering or activation patching.
We haven't demonstrated utility for downstream tasks or behavior modification.

Despite these limitations, our approach offers valuable insights into alternatives to the linear representation hypothesis and demonstrates viable intervention-based feature discovery. We view addressing these limitations as important future work rather than fundamental barriers.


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
