#import "./commands/main_commands.typ": *
// Custom commands - Simplified notation following ML conventions
// Reference: Xu et al. "Suggested Notation for Machine Learning" (2020)

#let comp = $limits(circle.big)$

// Sensitivity score: S (calligraphic)
#let Sens = $cal(S)$

// Distance/similarity - use standard notation
#let cosSim = $cos$  // Just cos, standard

// Penalties - use lambda (standard for regularization)
#let lamNorm = $lambda_("norm")$
#let lamSim = $lambda_("sim")$
#let epsThresh = $epsilon_("thresh")$

// Feature notation
#let feat = a => $f^((#a))$
#let xa = a => $x^((#a))$

// Utilities
#let targOff = $+ t$
#let rArr = $arrow.r.squiggly$
#let arr(x) = $arrow(#x)$
#let comment = x => [
  #set text(fill: gray)
  \/\/ #x]

// Data loading utilities
#let json_mappings = json("./toml_to_results_mapping.json")
#let get_res_index_path = toml_path => (
  json_mappings
    .at("toml_mappings")
    .at(toml_path)
    .at("directories")
    .at("results")
    + "/index.html"
)

#let LabelModel = "o4 Mini"

// Legacy aliases (for backward compatibility during transition)
#let TS = $cal(S)$
#let epsNorm = $lambda_("norm")$
#let epsSim = $lambda_("sim")$

