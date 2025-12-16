#import "../commands/main_commands.typ": *
#import "../custom_commands.typ": *

// TODO: need to fix this!
#show: eqrules



= Axiomatic Approach to Mechanistic Interpretability <sec:axiom>
We attempt to take an axiomatic approach to mechanistic interpretability, where we define a set of axioms relating a model and its interpretabile features.
Though we do not claim that these axioms are the only way to think about mechanistic interpretability, we believe that they provide a useful framework for understanding the inner workings of deep learning models.
Interestingly, the axioms which we define _do not_ require a feature sparsity assumption such as in existing sparse-auto encoder works #TODO[cite].
Rather, we define our axioms as follows:


#axiomH(title: "Fundemental Interpretability (Informal)")[
  The model's method of reasoning is fundamentally interpretable.
]

//#axiomH(title: "Additive Features (Informal)")[
//  The model's primary method of reasoning is through the residual stream, where features are added to the stream by different layers.
//  For example, if $u = ModelLR(a)(x^((a - 1)))$, then we assume that $u approx sum_(k) f_k$ for some set of features $f_k$.
//]

#axiomH(title: [Influential Features (Informal)])[
  A feature has some sort of influence within the model: either to the model's output or to the model's internal residual stream.
  For example, if $f_k$ is a feature added in by $ModelLR(a)$, then we assume that a downstream activation $x^((b))$ is influenced by $f_k$.
]

We now deviate from the standard mechanistic interpretability axiom, the linear feature hypothesis #TODO[cite], which assumes that features are linear in the residual stream.
We believe that our replacement axiom is one of the key insights of this work, as it takes into account the use of normalization and attention in modern deep learning models.
#axiomH(title: [Relative Norm Hypothesis])[
  A feature can be described by a _unit_ vector $s$ in $RR^dEmb$, and its "weight" is determined by the _cosine similarity_ (rather than inner-product) between the feature and the residual stream.
]

Lastly, we assume that the model's features are _token-preserving_, which may not be true in reality but simplifies mechanistic interpretability and is used in most mechanistic interpretability works.


#axiomH(title: [Token Preservation (Informal)])[
  The token by token representation of the model is preserved across layers. I.e. the $i$-th activation at layer $a$ $xa(a)_i$ is still "linked" in some way to the input token $x[i]$.
]

== Justifying the Axioms

=== Interpretability axiom
Often unstated, this axiom is the basis for mechanistic interpretability, and we assume that the model's method of reasoning is fundamentally interpretable.
Note that it is possible for the the other two axioms to hold without the fundemental interpretability axiom if the model's method of reasoning is foreign to humans #footnote[
  A simple but contrived example is as follows: imagine a model learns to do all if its reasoning in a dead, buried, and mysterious language such as Linear B.
  We would not be able to understand the model's reasoning, even if the model is doing some sort of reasoning, because we do not understand the language.
].

//=== The additive features axiom
//In a residual stream, each layer adds its own output to the stream.
//If we take the standard assumption to believe that each layer is doing some sort of self-contained reasoning and feature extraction, then we can assume that each layer is adding its own features to the residual stream, assuming linearity of features.
//
//We define a feature as a vector which is added to the residual stream by some layer in the model.
//So, we will write the $k$-th feature for layer $a$, $feat(a)_k$, as the vector added to the residual stream by the $a$-th layer.
//Specifically, we assume that $ ModelLR(a)(x^((a - 1))) - x^((a - 1)) approx c_k sum_(k) feat(a)_k. $
//for coefficients $c_k$.
//Then, to determine the presence of a feature, we will set the "feature score" ($FS$) to
//$
//  FS(feat(a)_k, x, i) = angle.l ModelLR(a)(xa(a - 1)[i]), feat(a)_k angle.r
//$
//Given that we assume that correlated features are almost orthogonal and anti-correlated features correspond to the same direction, we believe that the above inner product is a good measure of the presence of a feature.
//For example, say that $ModelLR(a)(x^((a - 1))) = sum_k' c_(k') feat(a)_(k')$ then if two features are present, we can assume that the two features are not anti-correlated #footnote[
//  Indeed this spells out a place where we could maybe jail break existing interpretability methods by forcing two anti-correlated features to be present!
//]
//#TODO[ clean up writing + refrences]
//
//where $x^((a - 1))$ is the input to the $a$-th layer and $ModelLR(a)(x^((a - 1)))$ is the output of the $a$-th layer.
//


=== The Influential Features Axiom
For this axiom, we assert that features have some sort of influence within the model.
In some sense, this axiom is already assumed in most existing mechanistic interpretability works, as existing works validate the existence of a feature by showing its influence on the model's output.
Indeed, current circuit-discovery works often rely on some notion of the influence of a feature to find it, such as in Refs.~@ferrandoInformationFlowRoutes2024 @hsuEfficientAutomatedCircuit2025 @Conmy2023Towards

Now, we give a formal definition of a feature and the "influence" of a feature.
To avoid a collision with exisiting definitions of influence (found in statistics, causal inference, and function analysis), we will use the term *treatment scores*#footnote[
  We first considered using the term "Intervention Score" but found that this terminology is already in use for a similar concept, though slightly more specific, in Paulo et al. @paulo2024automatically.
] to describe the influence of a feature on the model's output/ internal residual stream.

We define treatment scores ($TS$) in a similar manner to the "average treatment effect" in causal inference, though with some key differences.
In particular, treatment scores are defined over some objective over the output, describing how far, on average, the output changes when the feature is intervened on.

#definitionH(title: "Treatment Objective")[
  For interventions and pseudo-distance $PD : RR times RR -> RR_(>= 0)$, input $x$, and function $f : RR^d -> RR^m$, define the treatment objective as $ TO(x, s, alpha) = PD(f(x), f(mix(x, s), alpha)). $
  where $mix in MIX$ is a function which takes in an input $x$, a vector $s$ and a scalar $alpha in [0, 1]$,
  and returns a new input, such as by adding $alpha dot s$ to $x$.
  $s$ represents the "feature" and alpha the "amount" of the feature to mix into the input.
]

#definitionH(title: "Treatment Scores")[
  For interventions and pseudo-distance $PD : RR times RR -> RR_(>= 0)$, dataset $calD subset.eq RR^d$, and function $f : RR^d -> RR^m$, define the treatment score as $ TS(s) = limits(EE)_(x in calD, alpha in [0, 1]) [PD(f(x), f(mix(x, s, alpha)))]. $
  where $mix in MIX$.
]

Throughout the rest of this paper, we will fix the mixing function to be the miinimally invasive function which fixes the cosine similarity to $alpha$:

#definitionH(title: "Minimally Invasive Cosine Setting (MICS)")[
  For a vector $s$ and a scalar $alpha in [0, 1]$, define the minimally invasive mixing function, $MICS$, as:
  $
    MICS(x, s, alpha) = c dot s + x_perp
  $
  where
  $ c = frac(alpha dot ||x_perp||, ||s| sqrt(1 - alpha^2)|) $
  and
  $
    x_perp = x - "proj"_s (x) = x - frac(angle.l x \, s angle.r dot s, ||s||^2) dot s
  $
]
The MICS function is equipped with the following property:
#lemmaH[
  Fix some $s in RR^dEmb$ with non-zero norm.
  For any $x in RR^dEmb$, $x' = MICS(x, s, alpha)$,
  $||x' - x||$ is minimal for all possible $x'$ such that $cos(x', s) = alpha$.
]
#TODO[prove this lemma in appendix]
In the next subsection, we will justify our choice of mixing function due to the "relative norm hypothesis" axiom.

Then, for the pseudo-distance determining the amount of intervention, we will use cosine similarity, which is a common choice in the mechanistic interpretability literature.
#definitionH(title: "Cosine Similarity Pseudo-Distance")[
  For vectors $a, b in RR^dEmb$, define the cosine similarity pseudo-distance as:
  $
    PD(a, b) = (1 - cos(a, b)) / 2
  $
  where $ cos(a, b) = frac(angle.l a\, b angle.r, ||a|| ||b||) $ is the cosine similarity between vectors $x$ and $y$.
]

Though a plurality of pseudo-distances exist #footnote[
  Some of which have been tried with the author in initial experimentation
], we make our choices due to the following reasons:
+ *Simplicity*: both our intervention (addition) and pseudo-distance are simple and "nice" functions: i.e. they play well with gradient ascent and other heuristic based optimization methods
+ *Similarity to existing approaches*: much existing work uses cosine similarity as measure of similarity between two vectors in embedding space. #TODO[find reference]
+ *The residual stream*: within the transformer models which we study (and most modern-day transformers), we have a "residual stream" where vectors are added into said stream. We thus believe, as in our choice of $mix$, that features are added in a similar manner, and thus our choice of intervention is appropriate.

=== The relative norm hypothesis
We now provide a more formal description of the relative norm hypothesis as well as our justification for it.
#definitionH(title: "Relative Norm Hypothesis")[
  A feature can be described by a _unit_ vector $s$ in $RR^dEmb$ at a specific layer $a$ of the model.
  Its "weight" is determined by the _cosine similarity_ (rather than inner-product) between the feature and the residual stream.
  Specifically, given activations $x^((a))$ at layer $a$, a feature's score ($FS$) is defined as:
  $
    FS(x^((a)), s) & = cos(x^((a)), s) \
                   & = frac(angle.l x^((a))\, s angle.r, ||x^((a))||).
  $
]
We can now justify our choice of the mixing function to be $MICS$ as we can see that $MICS$ sets the feature score to $alpha$ while minimizing the distance between the original input and the modified input.

Now, we can justify our choice of the relative norm hypothesis axiom over the linear feature hypothesis.
First, note that most modern deep layer-by-layer models, such as transformers, use a normalization function or RMS function prior to each layer's computation.
Now consider the following (admittedly extreme) example assuming the linear feature hypothesis on the residual stream as used with SAEs:
- Let $y= x^((a))$ and $y' = x^((a))'$ be two different activations at layer $a$ such that $angle.l y, s_1 angle.r = angle.l y', s_1 angle.r = 2 tau_s_1$ for some threshold "activation" $tau_s_1$ for feature $s_1$. By the linear feature hypothesis, we expect $y$ and $y'$ to contain $s_1$ in the same way, i.e. the "quantity" of $s_1$ in $y$ and $y'$ is the same.
- But, consider if $y'$ has large norm when projected onto the space perpendicular to $s_1$, then $||y'|| >> ||y||$. Say that $||y'|| = 10 ||y||$.
- Assuming that our model uses a root mean square normalization, we then have that the activations following the normalization are $tilde(y) = frac(y, ||y||)$ and $tilde(y') = frac(y', ||y'||) = frac(y', 10 ||y||)$.
- Now, we can see that the feature score for $s_1$ in $tilde(y)$ is $10$ times less than in $tilde(y')$!

Many works in mechanistic interpretability get around the above issues by placing their SAE probes within the MLP or attenention heads, where normalization has already been applied.
Though this is a reasonable approach, it does not allow for feature discovery in the residual stream.
#TODO[
  So, why do we care? Maybe because features are "built" across layers?
  Speculation: this can explain why cross-coders work so well, as they are able to "build" features across layers: of course, they adopt more complexity!
]


=== The token preservation axiom
To the author's knowledge, this axiom has not been explicitly stated in the mechanistic interpretability literature but is implicitly assumed in most works.
For example, in circuit-discovery and sparse-auto encoder works, the authors often assume that the model's reasoning is token-by-token and that the feature related to $xa(a)[i]$ is semantically linked to the input token $x[i]$.
We are most sceptical of this axiom but are unsure as to how to get around it when interpreting what a feature semantically corresponds to #footnote[
  To justify our skepticism, consider a transformer model with standard attention heads.
  The attention mechanism is very much not token-by-token, in that it _transfers_ information from one token to another, and thus the attention heads are not semantically linked to the input tokens.
  So, if, for example, the other components of the model, such as the feed-forward layers, do not contribute much to the model's residual stream, then the "link" between the input token and the feature may be tenuous at best.
].
#TODO[I think that the lit has referenced it]

We view the taking of the influential features axiom as our key insight.
Rather than using influence to confirm a feature's presence or discover neurons associated with circuits, we use influence to _define_ what features are and how to find them.




== Treatment Scores on a Transformer-Based Language Model

#figure(
  caption: [
    An illustration of our notation in a similar manner to #ref(<fig:model>).
    $y_i^((a))$ represents the $i$-th token after the $a$-th layer with vector $s$ added in.
    Then, $y_(i + 2)^((b - 1))$ represents the $i + 2$-th token before the $b$-th layer.
    So, if we are looking at $TS_(a rArr b)^2(s)$, then we are looking at the average effect of adding $s$ into the $i$-th token after the $a$-th layer on the $i + 2$-th token before the $b$-th layer.
  ],
  [
    #frameOriginal(
      div-wrap-style: "display: grid; justify-content: center; align-items: center; margin-top: -5em; margin-bottom: -7em;",
      [
        #image("../fig-general.svg"),
      ],
    )
  ],
)<fig:notation>

First, fix a "target offset", $t$, which will indicate which token of the output will be used to calculate our treatment score.
Noteably, $t >= 0$, and we allow for $t = 0$ #footnote[
  As we later see, the setting of $t = 0$, i.e. looking at how the intervention on a token changes its downstream representation, seems surprisingly interpretable, sometimes being more interpretable than $t > 0$.
].

For a residual stream model, $Model$, and fixed context length, $nctx$, we will right
$
  &TS_(a rArr b)^t (s) &= Expec_(x in OO^nctx, i in [nctx]) [angle.l x^((b - 1))_(i targOff), y^((b - 1))_(i targOff) angle.r]
$
//$
//&TS_(a rArr b) (s) \ &= 1/2 dot EE_(x in OO^nctx, i in [nctx]) [1 - cos(x^((b))_(i targOff), y^((b))_(i targOff))]
//$
where $y^((a))_j = x^((a))_j$ for $j != i$ and $y^((a))_i = x^((a))_i + s$.
In words, $y^((a))$ is the same as $x^((a))$ except for the $i$-th token, which is replaced with $x^((a))_i + s$.
We provide a visualization of our notation in #ref(<fig:notation>).

Moreover, to denote the treatment score relative to the output of the model, we will write $ &TS_(a rArr O) (s) = Expec_(x in OO^nctx, i in [nctx]) [KL(Model(x)_(i targOff), Model(y)_(i targOff))] $


== Checking the Existence of a Features
Our feature is found as an intervention on the residual stream by adding in some vector $s$ to the $i$-th token in the $a$-th layer.
We can then ask, when does this feature exist by checking if a vector similar to $s$ was added to the residual stream prior to the $a$-th layer!

$
  FS(x_i, s) = angle.l ModelLR(a)(x^((a - 1)))[i], s angle.r
$

Unlike in existing works on sparse-auto encoders, we do not have a "cutoff" value for the feature's presence: i.e. we do not require that $FS(x_i, s) > eps$ for some fixed $eps$ to consider the feature to be present.
We leave the choice of cutoff to future works as we do not yet have a principled way to choose a cutoff value.

//#TODO[
//  In the code, maybe check all prior additions?? (i.e. all prior layers?)
//]
//Thus, for $a' in {1, dots, a - 1}$, we set the feature score, $FS$, as follows:
//$
//  FS(x_i, s) = max_(a') angle.l ModelLR(a')(x^((a' - 1)))[i], s angle.r.
//$
//In words, $FS(x_i, s)$ is the maximum inner-product between the $i$-th and the _addition_ into the residual stream at layer $a'$ and the vector $s$.
//
