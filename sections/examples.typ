#import "../commands/main_commands.typ": *
#import "@preview/lovelace:0.3.0": *
#import "../custom_commands.typ": *
#set list(
  indent: 1em, // Left margin for all items
  body-indent: 0.5em, // Additional indent for item content after the number
  spacing: 0.5em, // Vertical spacing between items
)


= Evaluating our Method <sec:found>
In this section, we will provide an exploration of the features we found for the Pythia-70M deduped model @biderman2023pythia.
We will vary the intervening layer, target layer, and token offset.
Recall that formally, for a model with $L$ layers, $nctx$ context length, token offset $t$, and intervention $s$,
we will set our objective to that of Equation #ref(<eq:tsscore>).
We also explore an unintended consequence of our feature discovery algorithm in #ref(<subsec:remove-feature>), where it discovers features which _remove_ a feature from the model rather than discover a feature.
For concrete details and parameters for our feature discovery algorithm see #ref(<sec:pythia-params>).

== Unintended Consequence: Removing Feature <subsec:remove-feature>
From experimentation, we find that our feature algorithm has an unintended consequence: it discovers directions $arr(s)$ which _remove_ a feature from the model when used with the $MICS$ function.
Specifically, recall that we optimize for $arr(s)$ to maximize the sensitivity relative to adding in $MICS$ where $y = MICS(arr(x), arr(s), alpha)$ sets $cos(y, arr(s)) = alpha$.
So, if say the feature $arr(s)$ is represented by a vector $-arr(s)$, then $arr(y) = MICS(arr(x), arr(s), alpha)$ will _remove_ the feature $arr(s)$ from the $y$.
Thus, our sensitivity score $TS_(a rArr b)^t (s)$ may still be high as we are still varying a feature via our mixing function but now the feature is $- arr(s)$ instead of $arr(s)$ as we would expect.

We overcome this issue by simply testing both #footnote[
  We view this as a temporary solution, and we plan to explore this issue further in future work.
]
discovered features $arr(s)$ and $-arr(s)$.
We call $arr(s)$ the "positive" feature and $-arr(s)$ the "negative" feature.

#let highlighted(x) = box(fill: yellow, text(fill: red, x))

#figure(
  //htmlswitch([TODO], [TODO]),
  box(stroke: 1pt, radius: 10%, inset: (y: 1em, x: 1em), align(left)[
    $TS_(2 rArr 4)^(1)$ Feature 9 Positive:
      - #highlighted([Recent]) advances in understanding...
      - #highlighted[Given] the current rise in abuse of 3,4-methylenedioxymethamphetamine...
      - #highlighted[For] several years, Samsung Electronic has introduced its newest flagship...

    $TS_(2 rArr 4)^(1)$ Feature 9 Negative:
      - Cyber Monday Update at Half#highlighted[-]timeCyber Monday 2014 is approaching half#highlighted[-]time...
      - ...Puroland is an approximately half#highlight[-]hour train ride from Shinjuku Station.
      - ...investigate change in nursing stress, burnout, self#highlight[-]compassion, mindfulness, and...

      
  ]),
  caption: [
    In the first image, our feature seems to be "weakly" interpretable, it fires in the beginning of a sentence but not clearly on a specific concept.
    In the second image, we negate the feature direction and discover that it is indeed interpretable as it fires on dashes between words.
    We highlight the feature token.
  ]
)


== Example of Selected Features
We now present some of the features we discovered using our feature discovery algorithm.
We hand curate the included features: we include all discovered features in an online-interactive demonstration at#TODO([Reference online source!]).
Due to the author's resource constraints, we only discover 10 features for each configuration, and then manually select the most interesting features to present here.
We stress that relative to existing sparse auto-encoder works, we only select the most interesting features out of a handful of features (10 positive and 10 negative per setting of $a, b, t$) rather than out of thousands or even millions of features.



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
        $TS_(2 rArr O)^0:$ A feature from layer $2$ of the Pythia 70M model with $0$ token offset.
        AAAhhK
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

            [$TS_(0 rArr 1)^1$ ],
            [1 positive],
            [Tail end of deeply nested bracket constructions--i.e. runs of consecutive closing delimiters],

            [$TS_(2 rArr 5)^0$],
            [3 positive],
            [
              Joining punction/ words used to mark ranges or spans—especially between dates, seasons or numeric intervals
            ],

            [$TS_(1 rArr 5)^0$],
            [1 positive],
            [
              Intermediate “.” for proper name abbreviation (e.g. N.Y, Nov., J., M.D.)
            ],
            [$TS_(1 rArr 2)^1$],
            [5 positive],
            [
              "Relation-marking" tokens--small words that introduce a semantic slot or parameter (like "at, up, down", etc.)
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
