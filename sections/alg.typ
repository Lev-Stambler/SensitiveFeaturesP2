#import "../commands/main_commands.typ": *
#import "../custom_commands.typ": *

#set list(
  indent: 1em, // Left margin for all items
  body-indent: 0.5em, // Additional indent for item content after the number
  spacing: 0.5em, // Vertical spacing between items
)



= How to Find Features <sec:alg>
We use gradient ascent to find features with high sensitivity scores, with a norm penalty $epsNorm$ to stay on the unit sphere:
$
  J(s) = [1 - epsNorm dot (||s|| - 1)^2] dot TS(s)
$
We use AdamW and iterate until convergence.

To find multiple features, we add a similarity penalty to previously found features $S$:
- Start with an empty set of features $S = emptyset$.
- For each new feature we:
  - Start with a random vector $s$ with norm $1$
  - If $|S| > 0$, calculate an overlap penalty $P_"sim"(s)$ with the features in $S$. By, setting
    $v_i = min (0, cos(s, s_i)^2)$ and then letting
    $ P_"sim"(s) = sum_(s_i in S) "softmax"(v_i) dot v_i $
  - Use stochastic gradient ascent to maximize the objective function:
    $ J(s) = (1 - epsSim P_"sim"(s)) dot TS(s) - epsNorm dot (||s|| - 1.0)^2 $

For a full description of the algorithm, see #ref(<alg:findSS>)#htmlswitch([.], [ within #ref(<app:alg>).])

