#import "../commands/main_commands.typ": *
#import "@preview/lovelace:0.3.0": *
#import "../custom_commands.typ": *
#set list(
  indent: 1em, // Left margin for all items
  body-indent: 0.5em, // Additional indent for item content after the number
  spacing: 0.5em, // Vertical spacing between items
)


= Evaluating our Method <sec:found>
We evaluate on Pythia-70M @biderman2023pythia, varying the intervention layer, target layer, and token offset per Equation #ref(<eq:tsscore>).
Section #ref(<subsec:remove-feature>) discusses an unexpected behavior where the algorithm finds "feature removal" directions.
See #ref(<sec:pythia-params>) for hyperparameters.

== Unintended Consequence: Removing Features <subsec:remove-feature>
Our algorithm sometimes finds directions $arr(s)$ that _remove_ rather than add a feature.
Since the mixing function sets $cos(y, arr(s)) = alpha$, if the true feature is $-arr(s)$, applying $"mix"(arr(x), arr(s), alpha)$ removes that feature—yet still achieves high sensitivity.

*Why this happens:* Our sensitivity objective is symmetric—removing an important feature from the residual stream changes downstream activations just as much as adding one. The optimization finds whichever direction produces larger gradients first, which may be the removal direction if that feature is already present in the training data.

*Our workaround:* We test both $arr(s)$ and $-arr(s)$, calling them "positive" and "negative" features respectively. This doubles evaluation cost but ensures we capture the interpretable direction.

*Implications:* This symmetry issue suggests our formulation may need refinement. Future work could break this symmetry by incorporating feature presence constraints or asymmetric objectives.

#let highlighted(x) = box(fill: yellow, text(fill: red, x))

#figure(
  //htmlswitch([TODO], [TODO]),
  box(stroke: 1pt, radius: 10%, inset: (y: 1em, x: 1em), align(left)[
    $cal(S)_(2 rArr 4)^(1)$ Feature 9 Positive:
      - #highlighted([Recent]) advances in understanding...
      - #highlighted[Given] the current rise in abuse of 3,4-methylenedioxymethamphetamine...
      - #highlighted[For] several years, Samsung Electronic has introduced its newest flagship...

    $cal(S)_(2 rArr 4)^(1)$ Feature 9 Negative:
      - Cyber Monday Update at Half#highlighted[-]timeCyber Monday 2014 is approaching half#highlighted[-]time...
      - ...Puroland is an approximately half#highlight[-]hour train ride from Shinjuku Station.
      - ...investigate change in nursing stress, burnout, self#highlight[-]compassion, mindfulness, and...

      
  ]),
  caption: [
    The positive feature fires at sentence beginnings (weakly interpretable). The negated feature fires on inter-word dashes (clearly interpretable). Feature tokens highlighted.
  ]
)


== Selected Features
We present hand-curated features (full results at #TODO([Reference online source!])).
Due to compute constraints, we discover 10 features per configuration (vs. thousands for SAEs) and select the most interpretable.



#if ishtml {
  [
    #figure(
      [
        #iframeExp(
          get_res_index_path(
            "configs/pythia-70m-0-offset-next-layer-pile/layer_1.toml",
          ),
        )
      ],
      caption: [
        $cal(S)_(2 rArr O)^0:$ A feature from layer $2$ of the Pythia 70M model with $0$ token offset.
      ],
    )
  ]
} else {
  [
    We provide a few examples of features we discover in #ref(<table:feats>).
    #figure(
      kind: "table",
      supplement: [Table],
      caption: [Selected features from the Pythia-70M model with $0$ token offset.],
      [
        #frameOriginal(
          table(
            columns: (auto, auto, auto),
            inset: 10pt,
            align: horizon,
            table.header([*Score Type*], [*Feature*], [*Description*]),

            [$cal(S)_(0 rArr 1)^1$ ],
            [1 positive],
            [Tail end of deeply nested bracket constructions—runs of consecutive closing delimiters],

            [$cal(S)_(2 rArr 5)^0$],
            [3 positive],
            [
              Joining punctuation and words marking ranges or spans—especially between dates, seasons, or numeric intervals
            ],

            [$cal(S)_(1 rArr 5)^0$],
            [1 positive],
            [
              Intermediate "." for proper name abbreviation (e.g. N.Y, Nov., J., M.D.)
            ],
            [$cal(S)_(1 rArr 2)^1$],
            [5 positive],
            [
              "Relation-marking" tokens—small words that introduce a semantic slot or parameter (like "at, up, down", etc.)
            ],

          ),
        )
      ],
    )<table:feats>

    To illustrate the above features in action, we provide a few images of the tokens which our features select in #ref(<app:examples>). #TODO[link to hosting website]
  ]
}
//
//== Unexplained Discoveries: The Target Norm's Importance
//We find that the target norm is a crucial hyper-parameter for our feature discovery algorithm.
//When $t > 0$, the wrong target norm, too high or too low, leads to the algorithm failing to find _any_ features with high treatment scores!
//We find this feature to be quite surprising, as we would expect a high target norm to be more likely to find high treatment scores, but it seems that the algorithm is unable to find features with high treatment scores when the target norm is too high.
//Moreover, we find that when $t = 0$, different target norms lead to the discovery of different features: we are not sure whether this is a consequence of our specific implementation or a more general property of the feature discovery algorithm.
//In this work, we get around these difficulties by the use of the AX optimization framework and the fact that our "mixing" function is randomized: i.e. we scale our features by a random factor between $0.0$ and $1.0$.
//We leave the exploration of this phenomenon to future work, but we want to note its importance here.
//
//#TODO[
//  show that the target norm is important for the feature discovery algorithm when $t > 0$ via tables
//]
//
