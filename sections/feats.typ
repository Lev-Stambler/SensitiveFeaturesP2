#import "../commands/main_commands.typ": *
#import "../custom_commands.typ": *

// TODO: need to fix this!
#show: eqrules

#if ishtml == false {
  show: thmrules
}
#show: thmrules



#set list(
  indent: 1em, // Left margin for all items
  body-indent: 0.5em, // Additional indent for item content after the number
  spacing: 0.8em, // Vertical spacing between items
)

= Axiomatic Approach to Mechanistic Interpretability <sec:axiom>
We attempt to take an axiomatic approach to mechanistic interpretability, where we define a set of axioms relating a model and its interpretabile features.
Though we do not claim that these axioms are the only way to think about mechanistic interpretability, we believe that they provide a useful framework for understanding the inner workings of deep learning models.
Interestingly, the axioms which we define _do not_ require a feature sparsity assumption such as in existing sparse-auto encoder works. //@Cunningham2023Sparse @Jing2025Sparse @Li2025Geometry @Peng2025Use.
Rather, we define our axioms as follows:


#axiomH(title: "Fundamental Interpretability (Informal)")[
  The model's method of reasoning is fundamentally interpretable.
]
Given that the above axiom is always employed in mechanistic interpretability, we will not elaborate on it.
Next, we define the following two axioms which we believe are key to mechanistic interpretability and novel to our work.

//#axiomH(title: "Additive Features (Informal)")[
//  The model's primary method of reasoning is through the residual stream, where features are added to the stream by different layers.
//  For example, if $u = ModelLR(a)(x^((a - 1)))$, then we assume that $u approx sum_(k) f_k$ for some set of features $f_k$.
//]

#axiomH(title: [Influential Features (Informal)])[
  A feature has some sort of influence within the model: either to the model's output or to the model's internal residual stream.
  For example, if $f_k$ is a feature added in by $ModelL(a)$, then we assume that a downstream activation $x^((b))$ is influenced by $f_k$.
]

We now deviate from the the linear feature hypothesis @park2023linear @kim2018interpretability @arora2016latent, which assumes that features are linear in the residual stream.
We believe that our replacement axiom is one of the key insights of this work, as it takes into account the use of normalization and attention in modern deep learning models.
#axiomH(title: [Relative Norm Hypothesis])[
  A feature can be described by a _unit_ vector $s$ in $RR^dEmb$, and its "weight" is determined by the _cosine similarity_ (rather than inner-product) between the feature and the residual stream.
]

//Lastly, we assume that the model's features are _token-preserving_, which may not be true in reality but simplifies mechanistic interpretability and is used in most mechanistic interpretability works.

//#axiomH(title: [Token Preservation (Informal)])[
//  The token by token representation of the model is preserved across layers. I.e. the $i$-th activation at layer $a$ $xa(a)_i$ is still "linked" in some way to the input token $x[i]$.
//]
//
We will now provide a more formal description and justification of each of these two axioms.

//== The Interpretability Axiom
//Often unstated, this axiom is the basis for mechanistic interpretability, and we assume that the model's method of reasoning is fundamentally interpretable.
//Note that it is possible for the the other two axioms to hold without the fundemental interpretability axiom if the model's method of reasoning is foreign to humans #footnote[
//  A simple but contrived example is as follows: imagine a model learns to do all if its reasoning in a dead, buried, and mysterious language such as Linear B.
//  We would not be able to understand the model's reasoning, even if the model is doing some sort of reasoning, because we do not understand the language.
//].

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


== The Sensitive Features Axiom <subsec:sensfeat>
#gridH(
  columns: (4fr, 5fr),
  [
    For this axiom, we assert that features have some sort of influence within the model.
    In some sense, this axiom is already assumed in most existing mechanistic interpretability works, as existing works validate the existence of a feature by showing its influence on the model's output.
    Indeed, current circuit-discovery works often rely on some notion of the influence of a feature to find it, such as in Refs.~@ferrandoInformationFlowRoutes2024 @hsuEfficientAutomatedCircuit2025 @Conmy2023Towards

    Now, we give a formal definition of a feature and the "influence" of a feature.
    To avoid a collision with existing definitions of influence (found in statistics, causal inference, and function analysis), we will use the term *sensitivity score*#footnote[
      We first considered using the term "Intervention Score" but found that this terminology is already in use for a similar concept, though slightly more specific, in Paulo et al. @paulo2024automatically.
    ] to describe the influence of a feature on the model's output/ internal residual stream.
    We define sensitivity scores ($TS$) in a similar manner to the "average treatment effect" in causal inference and sensitivity in boolean analysis @spirtes2010introduction @o2014analysis, though with some key differences.

  ],
  [

    #box(inset: (x: 1em))[
      #figure(
        caption: [
          //An illustration of our notation in a similar manner to #ref(<fig:model>).
          An illustration of $TS_(a rArr b-1)^2 (s)$ when $mix$ is the addition function.
          //$y_i^((a))$ represents the $i$-th token after the $a$-th layer with vector $s$ added in.
          //Then, $y_(i + 2)^((b - 1))$ represents the $i + 2$-th token before the $b$-th layer.
          //So, if we are looking at $TS_(a rArr b)^2(s)$, then we are looking at the average effect of adding $s$ into the $i$-th token after the $a$-th layer on the $i + 2$-th token before the $b$-th layer.
        ],
        [
          #frameOriginal(
            div-wrap-style: "display: grid; justify-content: center; align-items: center; margin-top: 0em; margin-bottom: 0em;",
            box(inset: (x: htmlswitch(-2em, -3em), y: htmlswitch(-2em, -5em)))[
              #image("../fig-general.svg", height: htmlswitch(30em, 40%)),
            ],
          )
        ],
      )<fig:notationTS>]
  ],
)

In particular, treatment scores are defined over some objective over the output, describing how far, on average, the output changes when the feature is intervened on.

#definitionH(title: "Sensitivity Objective")[
  For interventions and pseudo-distance $PD : RR times RR -> RR_(>= 0)$, input $x$, and function $f : RR^d -> RR^m$, define the treatment objective as $ TO(x, s, alpha) = PD(f(x), f(mix(x, s), alpha)). $
  where $mix in MIX$ is a function which takes in an input $x$, a vector $s$ and a scalar $alpha in [0, 1]$,
  and returns a new input, such as by adding $alpha dot s$ to $x$.
  The "feature" is represented by $s$ and $alpha$ represents the "amount" of the feature to mix into the input.
]

#definitionH(title: "Sensitivity Scores")[
  For interventions and pseudo-distance $PD : RR times RR -> RR_(>= 0)$, dataset $calD subset.eq RR^d$, and function $f : RR^d -> RR^m$, define the treatment score as $ TS(s) = limits(EE)_(x in calD, alpha in [0, beta]) [PD(f(x), f(mix(x, s, alpha)))]. $
  where $mix in MIX$ and $beta in [0, 1]$ is a scalar which determines the maximum amount of the feature to mix into the input.
]

We provide a visualization of our notation in #ref(<fig:notationTS>).

#definitionH(title: "Minimally Invasive Cosine Setting (MICS)")[
  For a vector $s$ and a scalar $alpha in [0, 1]$, define the minimally invasive mixing function, $MICS$, as:
  $
    MICS(x, s, alpha) = c dot s + x_perp
  $
  where
  $
    c = frac(alpha dot ||x_perp||, ||s|| sqrt(1 - alpha^2)) " and "
    x_perp = x - "proj"_s (x) = x - frac(angle.l x \, s angle.r, ||s||) dot s
  $
]
The MICS function is equipped with the following property:
#lemmaH[
  Fix some $s in RR^dEmb$ with non-zero norm.
  For any $x in RR^dEmb$, $x' = MICS(x, s, alpha)$,
  $||x' - x||$ is minimal for all possible $x'$ such that $cos(x', s) = alpha$.
]
We include a proof of this lemma in #ref(<app:missing-proof>).
In the next subsection, we will justify our choice of mixing function due to the "relative norm hypothesis" axiom.

Then, for the pseudo-distance determining the amount of intervention, we will use cosine similarity, which is a common choice in the mechanistic interpretability literature.
#definitionH(title: "Cosine Similarity Pseudo-Distance")[
  For vectors $a, b in RR^dEmb$, define the cosine similarity pseudo-distance as:
  $
    PD(a, b) = (1 - cos(a, b)) / 2 " where " cos(a, b) = frac(angle.l a\, b angle.r, ||a|| ||b||).
  $
]

Though a plurality of pseudo-distances exist #footnote[
  Some of which have been tried with the author in initial experimentation
], we use cosine similartiy as it is a common choice in the mechanistic interpretability literature and, as outlined in #ref(<subsec:relnorm>), it is a natural choice for our setting.
We leave the exploration of other pseudo-distances to future work.

#h3([Final Sensitivity Scores])
Now that we have choosen our mixing function and pseudo-distance, we can define the concrete sensitivity score which we will use for the remainder of this work.
We call $t$ the "target offset", which indicates how many tokens downstream we will look at the model's output; and, $a$ and $b$ are the layers of the model which we will use to calculate the sensitivity score.
$
  &TS_(a rArr b)^t (s) &= Expec_(x in OO^nctx, i in [nctx], alpha in [0, 2/3]) [cos(x^((b))_(i + t), y^((b))_(i + t))]
$<eq:tsscore>
where $y^((a))_j = x^((a))_j$ for $j != i$ and $y^((a))_i = MICS(x^((a))_i, s, alpha)$.



== The Relative Norm Hypothesis <subsec:relnorm>
We now provide a more formal description of the relative norm hypothesis as well as our justification for it.
#definitionH(title: "Relative Norm Hypothesis")[
  A feature can be described by a _unit_ vector $s$ in $RR^dEmb$ at a specific layer $a$ of the model.
  Its "weight" is determined by the _cosine similarity_ (rather than inner-product) between the feature and the residual stream.
  Specifically, given activations $x^((a))$ at layer $a$, a feature's score ($FS$) is defined as:
  $
    FS(x^((a)), s) = cos(x^((a)), s)
    = frac(angle.l x^((a))\, s angle.r, ||x^((a))||).
  $
]
We can now justify our choice of the mixing function to be the scaled addition function ($MICS$) as we can see that $MICS$ sets the feature score to $alpha$ #footnote[
  Throughout testing, we also tried a mixing function which would _fix_ the feature score to a specific $alpha in [0, 2/3]$. Interestingly, this mixing function did work somewhat but not as well as the MICS  which we present here.
  We believe that this is because the MICS function is (1) easy to optimize with gradient ascent and (2) is "minimally invasive" in that it only changes the input along the $s$ direction.
].



#h3([Justification of the Relative Norm Hypothesis])
We now argue why the relative norm hypothesis may be more natural over the linear feature hypothesis for models with a layer normalization/ root-mean-squared normalization function.
First, note that most modern deep layer-by-layer models, such as transformers, use a normalization function or RMS function prior to each layer's computation.
Now consider the following example assuming the linear feature hypothesis on the residual stream as used with SAEs:
- Let $y= x^((a))$ and $y' = x'^((a))$ be two different activations at layer $a$ such that $angle.l y, s angle.r = angle.l y', s angle.r = 2 tau_s$ for some threshold "activation" $tau_s$ for feature $s$. By the linear feature hypothesis, we expect $y$ and $y'$ to contain $s_1$ in the same way, i.e. the "quantity" of $s_1$ in $y$ and $y'$ is the same.
- But, if $y'$ has large norm when projected onto the space perpendicular to $s$, then $||y'|| >> ||y||$. Say that $||y'|| = 10 ||y||$.
- Assuming that our model uses RMS normalization, we then have that the activations following the RMS-norm are $tilde(y) = frac(y, ||y||)$ and $tilde(y') = frac(y', ||y'||) = frac(y', 10 ||y||)$.
- Now, we can see that the feature score for $s$ in $tilde(y)$ is $10$ times less than in $tilde(y')$!

Indeed, we can see that the above thought experiment may also explain why an activation can be composed of sparse features!
If we assume that the relative norm matters, than only a small amount of somewhat-orthogonal features can have a large relative norm, and thus a large feature score if we assume the relative norm hypothesis.
For example, say we have somewhat-orthogonal features $s_1, dots, s_N$ (i.e. $angle.l s_i, s_j angle.r <= 0.01$), and a feature is only present for activation $x$ if $cos(x, s_i) > 0.2$ #footnote[
  For sparsity to implicitly hold when considering the relative norm hypothesis, we need the threshold for a feature to be at least the square root of the overlap between the somewhat-orthogonal features, i.e. $cos(x, s_i) > sqrt(angle.l s_i\, s_j angle.r)$ for all $i != j$.
].

Then, we can use some basic linear algebra to show that only around $30$ features can be present in an activation at a time! We leave a further exploration of this to future work, but we note that this is a very small number of features compared to the number of features which can be present in an activation if we assume the linear feature hypothesis without sparsity.

//== Checking the Existence of a Features
//Our feature is found as an intervention on the residual stream by adding in some vector $s$ to the $i$-th token in the $a$-th layer.
//Moreover, by the relative norm hypothesis, we believe that the feature is only present if it has sufficient "weight" in the residual stream.
//Thus, we can define a "feature score" ($FS$) to determine the presence of a feature in the residual stream.
//Simply, for an activation $x_i^((a))$ at layer $a$ and feature vector $s$, we can define the feature score as the cosine similarity between the activation and the feature vector:
//
//$
//  FS(x_i, s) = cos(ModelL(a)(x)[i], s)
//$
//
//Unlike in existing works on sparse-auto encoders, we do not have a "cutoff" value for the feature's presence: i.e. we do not require that $FS(x_i, s) > eps$ for some fixed $eps$ to consider the feature to be present.
//We leave the choice of cutoff to future works as we do not yet have a principled way to choose a cutoff value.
//
////#TODO[
////  In the code, maybe check all prior additions?? (i.e. all prior layers?)
////]
////Thus, for $a' in {1, dots, a - 1}$, we set the feature score, $FS$, as follows:
////$
////  FS(x_i, s) = max_(a') angle.l ModelLR(a')(x^((a' - 1)))[i], s angle.r.
////$
////In words, $FS(x_i, s)$ is the maximum inner-product between the $i$-th and the _addition_ into the residual stream at layer $a'$ and the vector $s$.
////

