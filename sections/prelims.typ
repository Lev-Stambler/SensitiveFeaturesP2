#import "../commands/main_commands.typ": *
#import "../custom_commands.typ": *


= Preliminaries and Notation <sec:prelims>
We will introduce some notation and preliminary concepts that will be used throughout the paper.
We note that our notation is inspired by that of Elhage et al. @elhage2021mathematical, and we will use similar notation for the most part, though with some modifications to suit our needs.
Primarily, we will abstract the notation of transformers to a "layer-wise language model", a more general model type that subsumes transformers and other architectures such as diffusion models.
We choose this abstraction for its simplicity and generality as we can avoid specifying any specifics about the model's architecture beyond the fact that it is layer-wise and has a residual stream.


== Layer-wise Language Model

#gridH(
  columns: htmlswitch(1fr, (2fr, 3fr)),
  [
    We model auto-regressive architectures for language, such as transformers @vaswaniAttentionAllYou2023 @radfordImprovingLanguageUnderstanding,
    as layer-wise language models. Specifically,
    $
      Model = Unembed circ (limits(circle.big)_(ell in [L]) ModelL(ell)) circ Embed
    $
    where $Embed in RR^(dEmb times dVocab)$ is the embedding matrix, $Unembed in RR^(dVocab times dEmb)$ is the unembedding matrix, and $ModelL(ell) in RR^(nctx times dEmb) -> RR^(nctx times dEmb)$ is a layer in the model.
    We will write $x^((ell))$ to denote the activations corresponding to the $ell$-th layer, i.e.
    $ x^((ell)) = (limits(circle.big)_(i in [ell]) ModelL(i))(x) $ where $x^((0)) = Embed(x)$.
    Moreover, we will write $x^((ell))_i$ to denote the $i$-th token in the $ell$-th layer.
   // , i.e. $x^((ell))_i = vece_i dot x^((ell))$ where $vece_i$ is the $i$-th standard basis vector.
    We visualize our notation in #ref(<fig:model>).
  ],
  box(inset: (x: 1em))[
    //#TODO[why is cap pos nort working?]
    #figure(
      frameOriginal(
        div-wrap-style: "display: grid; justify-content: center; margin: -2em; zoom: 1.0",
        box(
          inset: (x: -4em, y: -7em),
          align(
            center,
            [
              #image("../fig-general_simp.svg", height: if ishtml { 30em } else { 45% }),
            ],
          ),
        ),
      ),
      caption: figure.caption(
        position: if ishtml { bottom } else { top },
        [
          Thick lines are the per-token residual stream; thin lines between the layer and stream.
        ],
      ),
    )<fig:model>],
)
//== Residual Streams in Language Models
//We further restrict our attention to language models with a residual stream, such as transformers, where we can re-write our model as:
//$
//  Model = Unembed circ (sum_(ell in [1, L]) ModelLR(ell) (x^((ell - 1)))) circ Embed.
//$
//In words, each layer $ModelLR(ell)$ takes the output of the previous layer, adds it to the input, and then applies a transformation to the result.
//This is in contrast to other architectures, such as recurrent neural networks, where the output of each layer is simply passed to the next layer without addition.
//In a model, the residual stream is then defined as the sum of the outputs of all layers as illustrated in #ref(<fig:model>).
//
//For the remainder of the paper, we will assume that our model is a layer-wise language model with a residual stream, and we will use the notation $ModelLR(ell)(x)$ to denote the addition of the $ell$-th layer on input $x$ to the residual stream.
//Note that $ModelL(ell) = sum_(j in [1, ell]) ModelLR(j)$.

