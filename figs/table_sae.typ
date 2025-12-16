#import "../commands/main_commands.typ": *
#import "../custom_commands.typ": *

#figure(
  kind: "table",
  supplement: [Table],
  caption: [Intervention Scores of randomly chosen SAE Features vs Random Features],
  [
    #frameOriginal(table(
      columns: (auto, auto, auto, auto, auto),
      inset: 10pt,
      align: center,
      table.header(
        [],
        [Direction Type],
        [Mean Score],
        [Std. Deviation],
        [95% Confidence Interval],
      ),

      table.cell(rowspan: 2)[EleutherAI/pythia-70m-deduped, Layer 0],
      [SAE Features n=100)],
      [8.52e-02], [1.99e-02], [(8.13e-02, 8.91e-02)],
      [Random Directions Features n=100)],
      [3.46e-02], [4.02e-03], [(3.38e-02, 3.53e-02)],
      table.cell(rowspan: 2)[EleutherAI/pythia-70m-deduped, Layer 1],
      [SAE Features n=100)],
      [1.12e-01], [3.61e-02], [(1.05e-01, 1.19e-01)],
      [Random Directions Features n=100)],
      [2.40e-02], [3.26e-03], [(2.33e-02, 2.46e-02)],
      table.cell(rowspan: 2)[EleutherAI/pythia-70m-deduped, Layer 2],
      [SAE Features n=100)],
      [1.92e-01], [7.71e-02], [(1.77e-01, 2.08e-01)],
      [Random Directions Features n=100)],
      [3.58e-02], [5.88e-03], [(3.47e-02, 3.70e-02)],
      table.cell(rowspan: 2)[EleutherAI/pythia-70m-deduped, Layer 3],
      [SAE Features n=100)],
      [4.02e-01], [1.11e-01], [(3.80e-01, 4.23e-01)],
      [Random Directions Features n=100)],
      [5.47e-02], [1.15e-02], [(5.25e-02, 5.70e-02)],
      table.cell(rowspan: 2)[EleutherAI/pythia-70m-deduped, Layer 4],
      [SAE Features n=100)],
      [9.90e-03], [2.27e-03], [(9.46e-03, 1.03e-02)],
      [Random Directions Features n=100)],
      [4.02e-03], [7.55e-04], [(3.87e-03, 4.17e-03)],
    ))
  ],
)<fig:sae-intervention>


