#import "../commands/main_commands.typ": *
#import "../custom_commands.typ": *

#set list(
  indent: 1em, // Left margin for all items
  body-indent: 0.5em, // Additional indent for item content after the number
  spacing: 0.5em, // Vertical spacing between items
)



= How to Find Features <sec:alg>
We use gradient ascent to find features with high sensitivity scores. A norm penalty $lamNorm$ encourages solutions to stay on the unit sphere:
$
  J(s) = [1 - lamNorm dot (||s|| - 1)^2] dot cal(S)(s)
$
We optimize with AdamW until convergence.

To find multiple diverse features, we add a similarity penalty to avoid duplicates. Given previously found features $S$:
- Start with an empty set $S = emptyset$.
- For each new feature:
  - Initialize a random unit vector $s$
  - If $|S| > 0$, compute an overlap penalty $P_"sim"(s)$ with existing features. Setting
    $v_i = min (0, cos(s, s_i)^2)$, we define
    $ P_"sim"(s) = sum_(s_i in S) "softmax"(v_i) dot v_i $
  - Maximize the objective:
    $ J(s) = (1 - lamSim P_"sim"(s)) dot cal(S)(s) - lamNorm dot (||s|| - 1.0)^2 $

For the full algorithm, see #ref(<alg:findSS>)#htmlswitch([.], [ within #ref(<app:alg>).])

