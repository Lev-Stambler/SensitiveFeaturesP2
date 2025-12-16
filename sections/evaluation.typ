#import "../commands/main_commands.typ": *
#import "../custom_commands.typ": *
#import "@preview/oxifmt:1.0.0"




= Comparing to SAEs <sec:comp>
We now provide some more empirical evidence for our method's efficacy.
Though we do not yet have a full evaluation suite as in Refs.~@paulo2024automatically @mueller2025mib for the effectiveness of our method.
First, we will explore how the primary existing method, sparse auto-encoders, find features which are highly intervening.
Then, we use a simple faithfulness test to evaluate the interpretability of the features we find.

== Relation to Sparse Auto-Encoders
SAEs use the linear representation hypothesis to model the activation stream; meanwhile, our method assumes that features are "relatively" important based on norms and thus are calculated via cosine similarity to the activation stream.
Surprisingly though, we still find that features discovered by SAEs have high sensitivity scores when compared to random features!
//Still, we find that the features discovered by SAEs have a high treatment score when using our $MICS$ mixing function.
Specifically, we compute the treatment score of 100 SAE features for the Pythia-70M-model and compare it to the treatment score of 100 random features.
As we can see in #ref(<fig:sae-intervention>), the SAE features have a higher intervention score as compared to random features across all $5$ different layers of the Pythia-70M model.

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
      I.e. for layer $i$ we compute $TS_(i rArr i + 1)^0$.
    ],
    position: bottom,
  ),
)<fig:sae-intervention>

#if true {
  [
    == Simple Faithfulness Test <sec:faith>
    To get a preliminary evaluation of the effectiveness of our discovered features, we perform a very simple and coarse faithfulness test.
    Mainly, we look at feature scores on highly sensitive vectors and use OpenAI's #LabelModel to automatically generate explanations for these vectors (see #ref(<subsec:explainprompt>) for the prompt which we use to generate explanations).
    Then, we run an automated faithfulness test to see if the features are indeed interpretable #footnote[For more details on the faithfulness test, see #ref(<subsec:faithprompt>).].
    The faithfulness test proceeds as follows:
    + Takes in the explanation generated.
    + Generates 50 sequences which should have the feature present (the matching sequence).
    + Generates 50 unrelated sequences which should not have the feature (the non-matching sequence).
    + Checks if the feature is present in the matching sequences and not present in the non-matching sequences. Compute an accuracy based on this check.

    For our discovered vectors, we will say that a feature is present in a sequence if the cosine similarity between the feature and the sequence's activation stream is above a cutoff threshold, $epsThresh$ for that feature #footnote[
      We determine $epsThresh$ via simple optimization to maximize the faithfulness score.
    ].
    For SAEs, we say that a feature is present if the feature has non-zero activation in the SAE.

    Note that our faithfulness test is not perfect, as it relies on #LabelModel's ability to generate explanations.
    Moreover, our test does not target a feature being present in a specific token but rather checks if the feature is present in the sequence as a whole, which is a limitation of our method.
    //In the case of the SAE features, our faithfulness test is the same except that we use the scores from the SAE feature discovery and do not include the cutoff threshold.
    We provide a comparison of the faithfulness scores of our discovered features to that of the SAE features in #ref(<fig:faithfulness>).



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


