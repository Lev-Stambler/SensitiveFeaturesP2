#import "../commands/main_commands.typ": *
#import "../custom_commands.typ": *

#set list(
  indent: 1em, // Left margin for all items
  body-indent: 0.5em, // Additional indent for item content after the number
  spacing: 0.5em, // Vertical spacing between items
)



= How to Find Features <sec:alg>
To find a single feature with high sensitivity score, we will use a simple gradient ascent algorithm.
To constrain our features to the unit sphere, we use a norm penalty, with constant $epsNorm$.
So, we randomly initialize $s_0 <- RR$ with $||s_0|| = 1$, and then set $s_(i + 1) = s_i = gamma nabla_s_i J(s_i)$ for
$
  J(s_i) = [1 - epsNorm dot (||s_i|| - 1)^2] dot TS(s_i)
$
with $TS(s_i)$ being computed over a minibatch of examples and $gamma$ being a small step size #footnote[
  Within our implementation, we use the AdamW optimizer to perform the gradient ascent rather than the above mentioned stochastic gradient descent approach, as it worked better in practice.
].
//where $TS(s)$ is the treatment score of the vector $s$ computed over a minibatch of examples.
We iterate this approach until convergence, or until we reach a maximum number of iterations.

We extend to finding multiple features by using a similar approach, but with an additional penalty for similarity to previously found features.
Specifically, we will keep a set of found features, $S$, and for each new feature $s$, we will compute its objective by adding in a similarity penalty to the objective function.
Specifically, we settle on penalizing via the cosine similarity between the new feature and the old features.
We find that using a "softmaxed" version of the cosine similarities works well.
In more detail, we find multiple features as follows:
- Start with an empty set of features $S = emptyset$.
- For each new feature we:
  - Start with a random vector $s$ with norm $1$
  - If $|S| > 0$, calculate an overlap penalty $P_"sim"(s)$ with the features in $S$. By, setting
    $v_i = min (0, cos(s, s_i)^2)$ and then letting
    $ P_"sim"(s) = sum_(s_i in S) "softmax"(v_i) dot v_i $
  - Use stochastic gradient ascent to maximize the objective function:
    $ J(s) = (1 - epsSim P_"sim"(s)) dot TS(s) - epsNorm dot (||s|| - 1.0)^2 $

For a full description of the algorithm, see #ref(<alg:findSS>)#htmlswitch([.], [ within #ref(<app:alg>).])

