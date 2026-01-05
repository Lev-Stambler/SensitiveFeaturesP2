#import "../commands/main_commands.typ": *
#import "../custom_commands.typ": *

#show : thmrules


= Missing Proof <app:missing-proof>
We now prove the lemma in #ref(<subsec:sensfeat>), which states the following:
#lemmaH[
  Fix some $s in RR^dEmb$ with non-zero norm.
  For any $x in RR^dEmb$, $x' = "mix"(x, s, alpha)$,
  $||x' - x||$ is minimal for all possible $x'$ such that $cos(x', s) = alpha$.
]

#proof[
  Let $s$ be a unit vector (without loss of generality, since we can normalize).
  The constraint $cos(x', s) = alpha$ means $angle.l x', s angle.r = alpha ||x'||$.

  We can decompose any vector $x'$ as $x' = c s + u$ where $u perp s$.
  Then $angle.l x', s angle.r = c ||s||^2 = c$ (since $s$ is unit), so our constraint becomes $c = alpha ||x'||$.

  Since $||x'||^2 = c^2 + ||u||^2$, we have $||x'||^2 = alpha^2 ||x'||^2 + ||u||^2$.
  Solving: $||x'||^2 (1 - alpha^2) = ||u||^2$, so $||x'|| = frac(||u||, sqrt(1 - alpha^2))$.

  Therefore $c = alpha ||x'|| = frac(alpha ||u||, sqrt(1 - alpha^2))$.

  Now, $||x' - x||^2 = ||c s + u - x||^2$. Decomposing $x = angle.l x, s angle.r s + x_perp$ where $x_perp perp s$:
  $||x' - x||^2 = ||(c - angle.l x, s angle.r) s + (u - x_perp)||^2 = (c - angle.l x, s angle.r)^2 + ||u - x_perp||^2$.

  To minimize this, we set $u = x_perp$ (minimizing the second term), giving us:
  $||x' - x||^2 = (c - angle.l x, s angle.r)^2$ where $c = frac(alpha ||x_perp||, sqrt(1 - alpha^2))$.

  This yields the mixing formula: $x' = frac(alpha ||x_perp||, sqrt(1 - alpha^2)) s + x_perp$ with $x_perp = x - frac(angle.l x\, s angle.r, ||s||^2) s$.
]


= Pythia-70M Feature Discovery Parameters <sec:pythia-params>
#let EPSNORM = 1.0
#let EPSSIM = 100.0

We briefly outline some fixed parameters we use in our feature discovery algorithm (#ref(<alg:findSS>)).
We find these parameters to work decently well #footnote[
  Notably, we set the similarity penalty quite high at $EPSSIM$.
  We found this to be necessary to ensure that the discovered features are not too similar to each other.
], but we note that they are not necessarily optimal.

We fix the normalization penalty to $lamNorm = EPSNORM$ and the similarity penalty to $lamSim = EPSSIM$.
We use standard AdamW parameters of $beta_1 = 0.9, beta_2 = 0.999$ and weight decay $0.01$ with a learning rate of $1e-3$.

#let NITS = "2,000"
For each feature, we run our feature discovery algorithm for $#NITS + 200 dot |calS|$ iterations with an early stop detection: i.e. for the first feature, we run for $2,000$ iterations, and for each subsequent feature, we run for an additional $200$ iterations to account for the increased complexity of the optimization problem.
If the sensitivity score does not improve for $50$ iterations, we stop the optimization and return the current feature.
We use an NVIDIA 4070 GPU with 8GB of memory to run our feature discovery algorithm #footnote[
  We note that our feature discovery algorithm is _not_ very memory intensive and can be run on consumer GPUs!
].
We use a mini-batch size of $32$ and a maximum sequence length of $150$ tokens.



//= Found Features <subsec:auto-found>
//#TODO[Move to appendix?]
//We are now finally ready to explore the features we found using our feature discovery algorithm.
//#h3([Pythia-70M])
//
//
//#set figure.caption(position: top)
//#for i in range(0, 5) {
//  [
//    #figure(
//      kind: "features",
//      supplement: [Features],
//      caption: box(width: 100%, align(
//        center,
//      )[Optimizing for $TS_(#i rArr O)^0$]),
//      [
//        #if ishtml [
//          #iframeExp(
//            get_res_index_path(
//              //"configs/EleutherAI_pythia-70m-deduped-1-offset-+1-EleutherAI_the_pile_deduplicated-hook_mlp_out/layer_"
//              //"configs/EleutherAI_pythia-70m-deduped-1-offset-+1-EleutherAI_the_pile_deduplicated-hook_resid_post/layer_" //"configs/EleutherAI_pythia-70m-deduped-0-offset-+1-EleutherAI_the_pile_deduplicated-hook_resid-post/layer_"
//              "configs/EleutherAI_pythia-70m-deduped-1-offset-+1-EleutherAI_the_pile_deduplicated-hook_mlp_out/layer_" //"configs/EleutherAI_pythia-70m-deduped-0-offset-+1-EleutherAI_the_pile_deduplicated-hook_resid-post/layer_"
//                + str(i)
//                + ".toml",
//            ),
//          )
//        ] else [
//          #TODO[Lev: we need alt!]
//        ]],
//    )
//  ]
//}
//#set figure.caption(position: bottom)

= Examples of Discovered Features <app:examples>
//#figure(
//  grid(
//    rows: 3,
//    image("../figs/Irish.png", width: 100%),
//    line(length: 100%),
//    image("../figs/Irish.png", width: 100%),
//  ),
//  caption: [
//    Within the right-most figure we have a feature represented by $arrow(s)$ and the right is for the feature $-arrow(s)$ #TODO[describe feature/ actually include!]
//  ],
//)

#figure(
  image("../figs/SeSa2b5t0F3Pos.png"),
  caption: [
    $cal(S)_(2 rArr 5)^0$, Feature 3 Positive.\
    _Explanation_: Joining punctuation and words marking ranges or spans—especially between dates, seasons, or numeric intervals
  ],
)


#figure(
  image("../figs/SeSa1b5t0F3Pos.png"),
  caption: [
    $cal(S)_(1 rArr 5)^0$, Feature 1 Positive.\
    _Explanation_: Intermediate "." for proper name abbreviation (e.g. N.Y, Nov., J., M.D.)
  ],
)

#figure(
  image("../figs/SeSa0b1t11Pos.png"),
  caption: [
    $cal(S)_(1 rArr 2)^1$, Feature 5 Positive.\
    _Explanation_: Tail end of deeply nested bracketed constructs—runs of consecutive closing delimiters
  ],
)

= Prompts for Evaluation <sec:prompts>
== Explanation Prompt <subsec:explainprompt>

To auto-generate explanations, we use the following system prompt:

#quote([
  \
  you are an expert in mechanistic interpretability. I will provide text examples where a specific
  feature in a language model has high activation. The activations appear in parentheses after each token.
  \
  your task is to provide a single, concise, abstract explanation of the concept this feature represents based on the highlighted tokens (highlighted by two stars, \*\*) and the context surrounding the token
  (consider the rest of the context as well being part of the explanation. I.e. if the samples are all different but the same language or describing some similar context like science, code, etc., feel free to use that context as a description)
  \
])


Then, we find the 10 messages (out a subset of The Pile-Deduped with 25,000 items @gao2020pile) with the highest activating token for a feature, and find the activation for each token in the feature, placing the activation in parentheses next to the token.
An example explanation prompt is as follows:

\
#quote([
  \
  Example: "For each sample, identify the most relevant tokens and explain the feature."
  \
])


== Faithfulness Test Generation Prompt <subsec:faithprompt>
To generate our faithfulness messages, we use the following system prompt:

#quote([
  \ You are a research assistant specializing in language model evaluation. I will provide an
  explanation of a feature's behavior. Your task is to generate a JSON object with two lists
  of short, diverse text examples for a faithfulness test:
  1. `positive_examples`: 10 examples that clearly match the explanation.
  2. `negative_examples`: 10 examples that do NOT match.

  Return in JSON with keys "positive_examples" and "negative_examples"
  \
])

Then, our main prompt simply passes in a potential explanation. For example,

#quote([
  \ "Tokens that appear at the beginning of sentences or after punctuation marks."
  \
])


#if not ishtml {
  [
    = Finding Features <app:alg>
    We now describe our algorithm for finding features in language models in full.
    #ref(<alg:findSS>) provides the full algorithmic description.
    #include "../figs/alg_disc.typ"
  ]
}

//= Comparing SAE Features <app:saecomp>
//#include "../figs/table_sae.typ"
//
= More Faithfulness Results <app:faithfulness>
#figure(
  [
    #image("../figs/faith_odd.png")
  ],
  caption: [
    Here, we compare the negative features found by our algorithm (i.e. when negating $s$)
    to the SAE features.
    The error bars represent a 95% confidence interval for the faithfulness scores.

    Notably, negative features do not seem to be as interpretable as the positive features, as they have a lower faithfulness score. Human evaluation of the negative features seems to confirm this as well.
  ],
)<fig:faithfulnessNeg>
