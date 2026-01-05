#import "../commands/main_commands.typ": *
#import "../custom_commands.typ": *
#import "@preview/oxifmt:1.0.0"




= Comparing to SAEs <sec:comp>
We compare our method to SAEs. Full evaluation suites @paulo2024automatically @mueller2025mib are left for future work.

== Relation to Sparse Auto-Encoders
Despite using different hypotheses (linear vs. relative norm), SAE features achieve high sensitivity scores under our metric.
We compare 100 SAE features to 100 random features on Pythia-70M. As #ref(<fig:sae-intervention>) shows, SAE features consistently outscore random features across all layers.

#let table_res = json("../figs/SAE_stats.json")
#let fmt(num, decimals: 3) = oxifmt.strfmt("{:." + str(decimals) + "}", num)

#let get_score(i, is_random) = if is_random {
  fmt(table_res.at("layer_details").at(i).at("random_mean"))
} else {
  fmt(table_res.at("layer_details").at(i).at("sae_mean"))
}

#figure(
  table(
    columns: 6,
    [*Layer*], [*0*], [*1*], [*2*], [*3*], [*4*],
    [*Random Scores*],
    [#get_score(0, true)],
    [#get_score(1, true)],
    [#get_score(2, true)],
    [#get_score(3, true)],
    [#get_score(4, true)],

    [*SAE Scores*],
    [#get_score(0, false)],
    [#get_score(1, false)],
    [#get_score(2, false)],
    [#get_score(3, false)],
    [#get_score(4, false)],

    [*Multiplicative Difference*],
    fmt(
      table_res.at("layer_details").at(0).at("multiplicative_difference"),
      decimals: 2,
    ),
    fmt(
      table_res.at("layer_details").at(1).at("multiplicative_difference"),
      decimals: 2,
    ),
    fmt(
      table_res.at("layer_details").at(2).at("multiplicative_difference"),
      decimals: 2,
    ),
    fmt(
      table_res.at("layer_details").at(3).at("multiplicative_difference"),
      decimals: 2,
    ),
    fmt(
      table_res.at("layer_details").at(4).at("multiplicative_difference"),
      decimals: 2,
    ),
  ),
  caption: figure.caption(
    [
      Comparing the sensitivity score of SAE features to random features.
      We compute the sensitivity score from the SAE layer to the next layer with 0 token offset.
      I.e. for layer $i$ we compute $cal(S)_(i rArr i + 1)^0$.
    ],
    position: bottom,
  ),
)<fig:sae-intervention>

#if true {
  [
    == Simple Faithfulness Test <sec:faith>
    We evaluate interpretability using an automated faithfulness test (prompts in #ref(<subsec:explainprompt>) and #ref(<subsec:faithprompt>)):
    + Use #LabelModel to generate explanations for high-sensitivity features.
    + Generate 50 sequences matching the explanation and 50 non-matching sequences.
    + Check if the feature activates on matching but not non-matching sequences.

    A feature is present if cosine similarity exceeds threshold $epsThresh$ (optimized per feature); for SAEs, presence means non-zero activation.

    Results in #ref(<fig:faithfulness>). Note: this test is imperfect—it relies on LLM-generated explanations and checks sequence-level rather than token-level activation.



    //    #figure(
    //      //kind: "algorithm",
    //      //supplement: [Algorithm],
    //      caption: [
    //        The algorithm for auto-faithfulness test; $epsThresh$ is determined via simple optimization to maximize the faithfulness score.
    //      ],
    //
    //      frameOriginal(
    //        pseudocode-list(
    //          booktabs: true,
    //          title: [Faithfulness Test],
    //        )[
    //          - *Input:* Intervention vector $s$, dataset $calD$, fixed constant $N$. Feature presence threshold, $epsThresh$.
    //          - *Output:* A set of intervening vectors $S = {s_1, ..., s_D}$.
    //          - #h(100%)
    //          + Use #LabelModel to generate $10$ sequences which it believes should have the feature present, $p_1, dots, p_10$  \ and $10$ sequences which it believes should not have the feature present, $n_1, dots, n_10$.
    //          + Check whether the feature is present in the 20 sequences generated.
    //          + Calculate the faithfulness score:
    //          - $
    //              FS(s, calD) = frac(1, 20) (
    //                sum_(i in [1, 10]) [FS(p_i, s) >= epsThresh]
    //                +
    //                sum_(i in [1, 10]) [FS(n_i, s) >= epsThresh]
    //              )
    //            $
    //          + *Return* $FS(s, calD)$
    //        ],
    //      ),
    //    )<alg:faith>
    //
    #figure(
      [
        #image("../figs/faith_even.png")
      ],
      caption: [
        Comparing the faithfulness scores of SAE features to our discovered features.
        The error bars represent a 95% confidence interval for the faithfulness scores.
        We only include the faithfulness scores for the "positive" found features (i.e. without negation of the feature as in #ref(<subsec:remove-feature>)).
        For comparisons with and without the negation see #ref(<app:faithfulness>).
      ],
    )<fig:faithfulness>
  ]
}


