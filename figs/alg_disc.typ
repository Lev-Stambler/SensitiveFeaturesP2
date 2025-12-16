#import "../commands/main_commands.typ": *
#import "../custom_commands.typ": *

#figure(
  //kind: "algorithm",
  //supplement: [Algorithm],
  caption: [Finding a dictionary of diverse, high-scoring intervening vectors using AdamW-based gradient ascent.],

  [
    #frameOriginal(
      pseudocode-list(
        booktabs: true,
        title: [Algorithm to Find Diverse Intervening Vectors],
      )[
        - *input:* Pre-trained model $calM$, dataset $calD$, dictionary size $D$, optimization steps $T$.
        - *hyper-parameters:* AdamW parameters, norm penalty $epsNorm$, similarity penalty $epsSim$.
        - Also, norm upper and lower bounds $c_"min"$ and $c_"max"$.
        - *parameters:* token offset $t$, starting layer $a$, impacted layer or output $b$
        - *output:* A set of intervening vectors $S = {s_1, ..., s_D}$.
        - #h(100%)
        + Initialize $S = {}$
        + *for* $i = 1, ..., D$ *do*
          + Initialize $s$ randomly with $||s||_2 = 1$.
          + Initialize AdamW optimizer $opt$ for $s$ with learning rate $lr$.
          + *for* $t = 1, ..., T$ *do*
            + Sample a mini-batch $B$ from $calD$.
            + Calculate the mini-batch treatment score:
              $TS_(a rArr b)^t (s)$ where the expected value is taken over the batch $B$.
            //+ $
            //    TS(s) = 1 / norm(B) sum_((x, pos) in B) [1 - cosSim(ModelL(x+s)[pos + 1], M(x)[pos + 1])]
            //  $ #comment[Intervention score on batch. The addition is done on the $i$-th token]
            + $P_"norm"(s) = (||s||_2 - c)^2$ #comment[Norm penalty]
            + $arrow(v)_"sim" [i] = min(0, ("cos_sim"(s, s'_i))^2)$ for $s'_i in S$ #comment[Pair-wise similarity penalty] #TODO[is it squared??]
            + $P_"sim" (s) = sum_i "softmax"(arrow(v)_"sim")[i] dot arrow(v)_"sim"[i]$ #comment[Softmaxed similarity penalty]
            + $J(s) = (1 - epsSim P_"sim"(s) ) TS(s) - epsNorm P_"norm"(s)$ #comment[Objective to maximize]
            + Compute gradient $g = nabla_s J(s)$
            + Update $s$ using AdamW with gradient $g$ and gradient ascent
          + *end for*
          + Add $s$ to $S$.
        + *end for*
        + *return* $S$
      ],
    )],
)<alg:findSS>


