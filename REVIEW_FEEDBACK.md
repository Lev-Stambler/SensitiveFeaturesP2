# Review 1
Summary: The authors introduce a new method for discovering features in language models based on sensitivity analysis, which they claim avoids the dependence of methods like SAEs on sparsity and the linear representation hypothesis.

Is the paper on topic?

Yes, the paper is explicitly motivated by discovering features from a transformer’s residual stream and contributes to some of the core methodological questions in mechanistic interpretability.
Are the paper’s claims correct and substantiated?

Both reviewers agree that the claims are not convincingly supported.
Reviewer bHtG questions the empirical evidence that the new approach is interesting, while rziL has some concerns about the theoretical arguments and conceptual framework.
Is the paper an exciting and valuable contribution?

Both reviewers found the novelty and direction exciting, but saw the contribution as not sufficiently valuable at this time.
Topic: 3: The paper is mostly aligns with our call for papers.
Confidence: 4: The area chair is confident but not absolutely certain
Correctness: 2: The paper's claims are somewhat substantiated, or the experiments could be improved to be made more robust.
Excitement: 2: Some members of the field would find the paper's claims interesting.
Recommendation: Reject

# Review 2
Summary:
By replacing the linear representation with a sensitivity and relative norm hypothesis, a novel feature discovery algorithm is developed.
Using a sensitivity score, this algorithm works by sequentially assembling a set of minimally overlapping (due to a penally term) and maximally sensitive features. Each feature is found using a gradient ascent algorithm.
A theoretical overview of this new technique is included with minimal derivations.
Code and a demo of features found are included.
Correctness: 2: The case is not convincingly supported.
Advances Understanding: 3: A useful, incremental contribution.
Clarity Of Presentation: 2: Poor. The writing is unclear or disorganized, making it difficult to follow the authors' arguments and evidence.
Workshop Interest: 4: High interest. Likely of high interest to a sub-community, or of some interest to most attendees.
Claims Calibration And Honesty: 2: Poor. The paper makes somewhat overhyped or overconfident claims.
Reproducibility: 4: Reproducible with a bit of effort.
Key Factors For Recommendation:
This is a genuinely interesting and novel stream of work. However, the presentation is poor and hard to follow and many of the central claims of the paper are not supported.

The authors are, in general, very forthcoming about the limitations of their work.
Clear effort has gone in to assembling open code and a nicely presented results app. However the code base is disorganised and not user friendly for those wanting to replicate.
The claim of relative interpretability in line 13 is not evidenced anywhere in the paper.
The negative feature problem seems sufficiently important that the authors should try to understand it in more depth before presenting this method.
Further discussion of the distinction between your hypothesis and the linear representation hypothesis (as started in lines 45-51) would be welcome. It is not stated if you view the two as mutually exclusive.
The implication that this method addresses the shortcoming of non 'global' features from SAEs (lines 25-26) is in tension with the dependence of your algorithm on a curated dataset to find features (line 574) and the non-independence of the vectors in the stocastichically assembled set due to the similarity penalty (line 592).
Lines 28-32 make a key point about the motivation for this work. But many different and unrelated shortcomings are conflated together. Explaining how your novel method fixes each of them would be welcome.
The 'Justification of the Relative Norm Hypothesis' section is welcome. However, it feels more like a intuitive explanation than a justification. Developing this with empirical evidence of if this kind of quirk actually occurs would develop it into the latter.
The notation in some equations seems overly complex and needs further explanations. Particularly eq (4),(8)
There are multiple spelling mistakes including in line 167.
The features identified in the attached dashboard to not seem exceptionally meaningful or interpretable as compared to those from SAEs.
While the authors are concerned about the slow practical implementations of this work, I do not think this is cause for concern for now. For now, they would do well to motivated the technique further.
Constructive Feedback:
I recommend the authors tone down some of their central claims and dedicate some time motivating and explaining the concepts introduced in section 3. Concretely:

Gain a better understanding of the negative feature problem and ensure it is accounted for in your hypotheses.
Take more time to explain in detail the dense mathematical notation in section 3.
Improving the code base (the limitations are acknowledged in the readme). Improve the documentation and remove any bloat.

# Review 3
Summary:
This paper takes up a popular topic in recent MI research: discovering interpretable directions in the activation spaces of neural networks (a.k.a. “features”). The authors explain that the apparently dominant approach of training sparse autoencoders (SAEs) on network activations is based on the linear representation hypothesis (LRH; briefly, that “concepts are represented linearly”) and the assumption of sparsity (that only a few concepts are represented for a given input).

They aim to develop an alternative method that does not rest on these assumptions, which finds directions based on the sensitivity of a network’s outputs to directional changes in activation space. In particular, they design a ‘greedy’, sequential approach to feature discovery based on a measure of sensitivity, and present early qualitative and quantitative results to compare their approach to SAEs on a small language model (Pythia-70m).

The paper’s core argument, that the ‘relative norm hypothesis’ (RNH) is a principled and distinct alternative to the LRH, is unconvincing. The LRH broadly states that “high-level concepts are represented linearly in the representation space of a model” (Park et al., 2023; emphasis mine). The specific formulation of a feature as a unit vector, with importance measured by its projection onto a given activation vector, is a common instantiation of the LRH, not a departure from it.

Furthermore, the RNH is not a hypothesis as such. The critical distinction is that the LRH hypothesizes a relation between an external entity (“high-level concepts”) and a mathematical or computational one (“linear representations”), whereas the RNH proposes a specific definition of a feature.

Correctness: 2: The case is not convincingly supported.
Advances Understanding: 3: A useful, incremental contribution.
Clarity Of Presentation: 3: Fair. The paper is generally understandable, but requires some effort from the reader and has room for improvement.
Workshop Interest: 3: Moderate interest. Interesting to a specific sub-community.
Claims Calibration And Honesty: 3: Fair. Some claims may be slightly overstated or could benefit from more nuance, and may mislead a casual reader.
Reproducibility: 4: Reproducible with a bit of effort.
Key Factors For Recommendation:
Strengths:

The paper correctly identifies several key assumptions and limitations of the popular SAE framework, providing some motivation for exploring alternative approaches. The authors are commendably upfront about their method’s limitations, including the small scale of experiments, the difficulty of scaling up the sequential algorithm, and the heuristic nature of some design choices and hyperparameters.

The authors make a good effort to explain their approach mathematically and to support aggregate quantitative results with qualitative examples of discovered features.

Weaknesses:

As Park et al. (2023) discuss, “linear representation” has multiple interpretations, including the one used here. Several concepts introduced as “hypotheses” or “principles” are actually definitions: for example, Principle 3.3 simply defines the weight of a feature as its cosine similarity with the activation vector (as opposed to a latent activation corresponding to a decoder weight vector in the SAE framework).

The empirical validation is confined to a single, small model (Pythia-70m). The authors’ justification (the availability of SAEs to compare against, and its prior study by Cunningham et al., 2022, for example) is somewhat weak, given that open-source tooling for training and evaluating SAEs has advanced considerably in recent years. The small scale makes it difficult to assess the generalizability of the method, and may be a consequence of its lack of scalability (acknowledged by the authors). Given the pre-existing challenges of scaling interpretability methods, a new approach that is less scalable is a difficult proposition.

The presentation introduces a burden of new, sometimes redundant notation and definitions, which make the paper’s core contributions more difficult to identify and evaluate. As a minor point, the title of the OpenReview submission contains a typo: “Assumptionsa” should read “Assumptions”.

Constructive Feedback:
SAEs are but one approach to decomposing model representations into a sparse linear combination of signals or “features”. It would be valuable to explore how the method relates to other approaches to this decomposition, such as the matching pursuit algorithm (which also takes a ‘greedy’, sequential optimization approach). Framing the method in this context, instead of only with reference to the SAE paradigm, would help to clarify its novelty.

I would advise the authors to reconsider the distinction drawn between the RNH and LRH. It would be more accurate and productive to focus on the merits of their specific measures (e.g., cosine similarity as a measure of feature ‘strength’). This is particularly important given the acknowledged issues with the method, such as the distinction between ‘adding’ and ‘removing’ features.

A more compelling case could also be made by expanding the empirical comparison to SAEs, such as applying the method to a broader range of open-source model families and sizes, and adapting broader evaluation metrics for feature discovery to the method, where possible.

