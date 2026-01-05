#import "../commands/main_commands.typ": *
#import "../custom_commands.typ": *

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
We define axioms relating a model to its interpretable features.
Unlike SAE approaches, our axioms do not require sparsity. //@Cunningham2023Sparse @Jing2025Sparse @Li2025Geometry @Peng2025Use.


#axiomH(title: "Fundamental Interpretability (Informal)")[
  The model's method of reasoning is fundamentally interpretable.
]
This axiom is standard in mechanistic interpretability. Our novel contributions are the following two axioms.

//#axiomH(title: "Additive Features (Informal)")[
//  The model's primary method of reasoning is through the residual stream, where features are added to the stream by different layers.
//  For example, if $u = ModelLR(a)(x^((a - 1)))$, then we assume that $u approx sum_(k) f_k$ for some set of features $f_k$.
//]

#axiomH(title: [Influential Features (Informal)])[
  A feature has some sort of influence within the model: either to the model's output or to the model's internal residual stream.
  For example, if $f_k$ is a feature added in by $ModelL(a)$, then we assume that a downstream activation $x^((b))$ is influenced by $f_k$.
]

Building on the linear representation hypothesis @park2023linear @kim2018interpretability @arora2016latent, we use cosine similarity instead of inner products. This choice is natural for modern architectures with layer normalization, where relative magnitudes matter more than absolute values:
#axiomH(title: [Cosine Feature Representation])[
  A feature is a _unit_ vector $s in RR^dEmb$, and its "weight" is the _cosine similarity_ between $s$ and the residual stream.
]

We now formalize these axioms.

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
    This axiom states that features influence the model—an assumption implicit in existing work that validates features by their effect on outputs @ferrandoInformationFlowRoutes2024 @hsuEfficientAutomatedCircuit2025 @Conmy2023Towards.

    We formalize this as a *sensitivity score*#footnote[
      We avoid "intervention score" as Paulo et al. @paulo2024automatically use similar terminology.
    ], analogous to average treatment effects in causal inference @spirtes2010introduction @o2014analysis.

  ],
  [

    #box(inset: (x: 1em))[
      #figure(
        caption: [
          An illustration of $cal(S)_(a rArr b-1)^2 (s)$ when the mixing function adds $s$ to the activation.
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

Sensitivity scores measure how much the output changes on average when we intervene on a feature.

#definitionH(title: "Sensitivity Score")[
  Given a distance function $d : RR^m times RR^m -> RR_(>= 0)$, a dataset $calD subset.eq RR^d$, and a model $f : RR^d -> RR^m$, the sensitivity score measures how much an intervention changes the output:
  $ cal(S)(s) = limits(EE)_(x in calD, alpha in [0, beta]) [d(f(x), f("mix"(x, s, alpha)))]. $
  Here $"mix"(x, s, alpha)$ is a mixing function that combines input $x$ with feature direction $s$ at strength $alpha in [0, 1]$.
  The scalar $beta$ bounds the intervention strength.
]

We visualize this in #ref(<fig:notationTS>). The key question is: how should the mixing function combine $x$ and $s$?

#definitionH(title: "Minimal Mixing Function")[
  We define $"mix"(x, s, alpha)$ to produce a vector with cosine similarity $alpha$ to feature $s$ while minimally perturbing $x$:
  $
    "mix"(x, s, alpha) = c dot s + x_perp
  $
  where $x_perp = x - "proj"_s (x)$ is the component of $x$ orthogonal to $s$, and
  $
    c = frac(alpha dot ||x_perp||, ||s|| sqrt(1 - alpha^2)).
  $
]

This mixing function is optimal in a precise sense:
#lemmaH[
  For any $x in RR^dEmb$ and unit vector $s$, the function $"mix"(x, s, alpha)$ achieves the minimal perturbation $||x' - x||$ among all $x'$ satisfying $cos(x', s) = alpha$.
]
Proof in #ref(<app:missing-proof>). This choice is natural given our cosine-based feature representation: the mixing function sets the feature's weight to exactly $alpha$.

For the distance function, we use cosine similarity:
#definitionH(title: "Cosine Distance")[
  For vectors $a, b in RR^dEmb$:
  $
    d(a, b) = (1 - cos(a, b)) / 2.
  $
]

Other distance functions are possible; we use cosine similarity to align with our cosine-based feature representation.

#h3([Attempt One: Sensitivity Score])
In our first attempt, we define the sensitivity score to measure how much intervening on a feature at layer $a$ affects the model's output where 
the score depends on three parameters, the intervention layer $a$, the target layer $b$, the token offset $t$. 
Formally,
$
  cal(S)_(a rArr b)^t (s) = Expec_(x in OO^nctx, i in [nctx], alpha in [0, 2/3]) [cos(x^((b))_(i + t), y^((b))_(i + t))]
$<eq:tsscore>
Here $y$ is identical to $x$ except at position $i$ of layer $a$, where we apply the mixing function: $y^((a))_i = "mix"(x^((a))_i, s, alpha)$.

Unfortunately, this definition has a major flaw, what we term the "negative feature" problem.
#TODO[move part from below up here and show picture]

#h3([Solving the Negative Feature Problem: Directional Sensitivity Score])
In order to solve the negative feature problem, we modify the sensitivity score to measure the change in output activation, conditioned on the feature not being present in the input.
Formally,
$
cal(S)_(a rArr b-)^t (s) = Expec_(x in calY, i in [nctx], alpha in [0, 2/3]) [d(x^((b))_(i + t), y^((b))_(i + t)) | cos(x^((a))_i, s) < 0]
$
where
$
calY = {|cos(s, y)| < eps_"check" | y in calD}.
$
We can also define a "soft" variant of this score using a weighting function instead of a hard cutoff #footnote[
  We will use the soft variant in practice as we can perform gradient-based optimization over it.
].
#definitionH(title: "Directional Sensitivity Score")[
  Given a weighting function $w : RR -> RR_(>= 0)$, we define the directional sensitivity score as
  $
    cal(S)_(a rArr b-)^t (s) = EE_(x in calY', i in [nctx], alpha in [0, 2/3]) [w(cos(x^((a))_i, s)) dot d(x^((b))_(i + t), y^((b))_(i + t))].
  $
]
where $calY'$ consists of samples from $x in calD$ weighted and normalized by the sum of $exp(-cos^2(x^((a))_i, s))$.
Formally, for a sampled set $calX subset.eq calD$,
$
calY' = {x in calX} "with probability" frac(exp(-cos^2(x^((a))_i, s)), sum_(x' in calX) exp(-cos^2(x'^((a))_i, s))).
$

#TODO[expectations should be over dataset + token positions + alpha]
#TODO[define $eps_"check"$]



== Justification for Cosine Similarity <subsec:relnorm>
We now justify our choice of cosine similarity for measuring feature presence.
#definitionH(title: "Feature Weight")[
  A feature is a _unit_ vector $s in RR^dEmb$ at layer $a$. Its weight in activation $x^((a))$ is the _cosine similarity_:
  $
    "weight"(x^((a)), s) = cos(x^((a)), s) = frac(angle.l x^((a))\, s angle.r, ||x^((a))||).
  $
]
This justifies our mixing function: it sets the feature weight to exactly $alpha$.



#h3([Why Cosine Over Inner Products?])
Cosine similarity is more natural than inner products for models with layer normalization (LayerNorm, RMSNorm).
Consider using inner products: if $angle.l y, s angle.r = angle.l y', s angle.r$, both activations would have the same "amount" of feature $s$.
But if $||y'|| = 10 ||y||$, after RMS normalization ($tilde(y) = y / ||y||$), the effective feature strength in $tilde(y')$ is 10× lower than in $tilde(y)$. Cosine similarity accounts for this automatically.

#h3([Sparsity from Geometry])
This formulation also explains feature sparsity without assuming it.
With nearly-orthogonal features ($angle.l s_i, s_j angle.r <= 0.01$) and a presence threshold of $cos(x, s_i) > 0.2$, basic linear algebra shows at most ~30 features can be simultaneously present. Sparsity emerges from the geometry of high-dimensional spaces, not as an external assumption.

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

