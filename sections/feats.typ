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

Unlike the linear representation hypothesis @park2023linear @kim2018interpretability @arora2016latent, which uses inner products, we use cosine similarity—naturally accounting for normalization layers:
#axiomH(title: [Relative Norm Hypothesis])[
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

Sensitivity scores measure how much the output changes on average when we intervene on a feature.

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
MICS satisfies a key optimality property:
#lemmaH[
  For any $x in RR^dEmb$ and unit $s$, $MICS(x, s, alpha)$ achieves the minimal $||x' - x||$ among all $x'$ with $cos(x', s) = alpha$.
]
Proof in #ref(<app:missing-proof>). We justify MICS via the relative norm hypothesis in the next subsection.

For the pseudo-distance, we use cosine similarity:
#definitionH(title: "Cosine Similarity Pseudo-Distance")[
  For vectors $a, b in RR^dEmb$, define the cosine similarity pseudo-distance as:
  $
    PD(a, b) = (1 - cos(a, b)) / 2 " where " cos(a, b) = frac(angle.l a\, b angle.r, ||a|| ||b||).
  $
]

Other pseudo-distances are possible; we use cosine similarity as it aligns with the relative norm hypothesis (#ref(<subsec:relnorm>)).

#h3([Final Sensitivity Scores])
With our mixing function and pseudo-distance defined, we specify the sensitivity score used throughout this work.
Here $t$ is the token offset, $a$ is the intervention layer, and $b$ is the target layer:
$
  &TS_(a rArr b)^t (s) &= Expec_(x in OO^nctx, i in [nctx], alpha in [0, 2/3]) [cos(x^((b))_(i + t), y^((b))_(i + t))]
$<eq:tsscore>
where $y^((a))_j = x^((a))_j$ for $j != i$ and $y^((a))_i = MICS(x^((a))_i, s, alpha)$.



== The Relative Norm Hypothesis <subsec:relnorm>
We now formalize and justify the relative norm hypothesis.
#definitionH(title: "Relative Norm Hypothesis")[
  A feature is a _unit_ vector $s in RR^dEmb$ at layer $a$. Its weight is the _cosine similarity_ to the residual stream:
  $
    FS(x^((a)), s) = cos(x^((a)), s) = frac(angle.l x^((a))\, s angle.r, ||x^((a))||).
  $
]
This justifies MICS: it sets the feature score to exactly $alpha$.



#h3([Justification of the Relative Norm Hypothesis])
The relative norm hypothesis is more natural for models with layer/RMS normalization.
Consider the linear hypothesis: if $angle.l y, s angle.r = angle.l y', s angle.r$, both activations contain the same "amount" of feature $s$.
But if $||y'|| = 10 ||y||$, then after RMS normalization ($tilde(y) = y / ||y||$), the feature score for $s$ is 10× lower in $tilde(y')$ than $tilde(y)$.

This also explains feature sparsity without assuming it.
With nearly-orthogonal features ($angle.l s_i, s_j angle.r <= 0.01$) and a presence threshold of $cos(x, s_i) > 0.2$, basic linear algebra shows at most ~30 features can be simultaneously present—sparsity emerges from geometry.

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

