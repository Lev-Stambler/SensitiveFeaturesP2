# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a research paper repository for "Feature Discovery from Axiomatic Principles" using Typst for document preparation. The paper proposes an intervention-based alternative to sparse autoencoders (SAEs) for finding interpretable features in language models, based on a causal sensitivity score.

The repository contains academic paper source files, figures, and custom Typst commands for a NeurIPS 2025 submission.

## Building the Paper

The main paper file is `nips.typ`. To compile:

```bash
typst compile nips.typ
```

This generates `nips.pdf`.

Alternative entry points:
- `__main.typ` - Uses arkheion template with more detailed outline
- `nips-short.typ` - Template example file
- `blog.typ` - Blog post version

## File Structure

### Main Document Files
- `nips.typ` - Main NeurIPS 2025 paper submission
- `__main.typ` - Alternative paper version with arkheion template
- `custom_commands.typ` - Paper-specific mathematical notation and custom commands (e.g., $\mathcal{Se}$, $\text{MIX}$, $\cos_{\text{sim}}$)
- `zot.bib` - Bibliography file

### Content Sections (sections/)
Paper sections are modular:
- `introduction.typ` - Introduction with contributions and limitations
- `prelims.typ` - Preliminaries and notation
- `feats.typ` - Feature discovery axioms and formulation
- `alg.typ` - Algorithm description
- `examples.typ` - Example features found
- `evaluation.typ` - Evaluation results
- `app.typ` - Appendix content

### Figures (figs/)
- `alg_disc.typ` - Algorithm figures
- `table_sae.typ` - SAE comparison tables
- Various PNG files for evaluation results (e.g., `faith_all.png`, feature examples)
- `SAE_stats.json` - Data for SAE statistics

### Commands and Templates
- `commands/` - Symlink to `/home/lev/code/typst/levs-commands/` containing reusable Typst utilities
- `bloated-neurips/` - NeurIPS template files (based on `@preview/bloated-neurips:0.7.0`)

### Figure Generation
- `fig-general.typ` and `fig-general_simp.typ` - Standalone figure documents
- `fig-gen.sh` - Auto-recompilation script using inotifywait to watch for changes and regenerate SVG/PDF figures

## Custom Commands

The paper uses custom mathematical notation defined in `custom_commands.typ`:
- `#TS` - Sensitivity score ($\mathcal{Se}$)
- `#mix`, `#MIX` - Mixing operations
- `#cosSim` - Cosine similarity
- `#feat(a)` - Feature notation $f^{(a)}$
- `#epsNorm`, `#epsSim` - Epsilon parameters
- And many more domain-specific notations

## Dependencies

Typst packages used (via `#import "@preview/..."`):
- `bloated-neurips:0.7.0` - NeurIPS 2025 template
- `defined:0.1.0` - Conditional compilation
- `arkheion:0.1.0` - Alternative paper template
- `lovelace:0.3.0` - Algorithm typesetting
- `physica:0.9.4` - Physics notation
- `ouset:0.2.0` - Over/underset utilities

## Git Workflow

Main branch: `master`

Recent work includes simplification and tightening of the paper content. The repository tracks:
- Deleted: `main.typ` (replaced by `nips.typ`)
- Modified: `commands` symlink, `nips.pdf`
- Untracked: `__main.typ` (alternative version)

## Data Files

- `toml_to_results_mapping.json` - Maps TOML configuration files to result directories
- `SAE_stats.json` (in figs/) - Statistics for SAE comparison

## Output Artifacts

- `outputs/` - Symlink to `../outputs/` for experimental results
- Various `.pdf`, `.svg`, `.html` files generated from Typst sources


## Notes for Claude Code

When working with this repository, please:
- Compile nips.typ to generate the main paper PDF to ensure formatting is correct and no errors occur.
