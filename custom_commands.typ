#import "./commands/main_commands.typ": *
// Custom commands go here

#let comp = $limits(circle.big)$

#let mix = $mono("mix")$
#let MIX = $sans("MIX")$
#let PD = $sans("PD")$
#let TS = $cal("Se")calS$
#let TO = $cal("T")calO$
#let targOff = $+ t$
#let rArr = $arrow.r.squiggly$
#let arr(x) = $arrow(#x)$
#let FS = $sans("FS")$
#let KL = $sans("KL")$
#let SKL = $"symm-"sans("KL")$
#let feat = a => $f^((#a))$
#let xa = a => $x^((#a))$
#let cosSim = $cos"_sim"$

#let epsNorm = $eps_("norm")$
#let epsSim = $eps_("sim")$
#let opt = $sans("OPT")$
#let pos = $sans("pos")$
#let comment = x => [
  #set text(fill: gray)
  \/\/ #x]
#let Loss = $sans("Loss")$


#let epsThresh = $eps_("thresh")$

#let json_mappings = json("./toml_to_results_mapping.json")
#let get_res_index_path = toml_path => (
  json_mappings
    .at("toml_mappings")
    .at(toml_path)
    .at("directories")
    .at("results")
    + "/index.html"
)

#let MICS = $mono("MICS")$

#let LabelModel = "o4 Mini"

