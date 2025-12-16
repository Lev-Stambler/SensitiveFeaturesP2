#import "./commands/main_commands.typ": *
#import "./custom_commands.typ": *

#import "@preview/cetz:0.4.1"
#import "@preview/touying:0.6.1": *

#set page(
  fill: none,
  height: auto,
  width: auto,
)

#cetz.canvas(length: 2.5em, {
  import cetz.draw: *

  let startY = 0
  let startX = 0
  let segLen = 2
  let offX = 1.5
  let NLines = 3

  let SKINNY_ADD = (paint: rgb(0, 0, 0), dash: "dashed", thickness: 0.1em)

  let THICK_STYLE = (
    paint: rgb(100, 100, 100),
    dash: "solid",
    thickness: 0.4em,
  )
  let fontSize = 3.5em
  let fontSizeSm = 1.5em

  // Layer
  // // TODO: how to add text content
  let boxLayer = (m, pX, pY, label) => content(
    pX,
    pY,
    name: label,
    box(
      align(center, [
        #set align(horizon)
        #text(size: fontSizeSm, m)
      ]),
      stroke: (red + 2pt),
      radius: 20%,
      width: 100%,
      height: 100%,
      inset: 1em,
    ),
  )

  boxLayer(
    "Layer A",
    (startX - offX, startY + 1.5 * segLen),
    (startX - 3 * offX, startY + 2.5 * segLen),
    "layer-a",
  )
  boxLayer(
    "Layer B",
    (startX - offX, startY + 4.5 * segLen),
    (startX - 3 * offX, startY + 5.5 * segLen),
    "layer-b",
  )

  // Starting lines
  for i in range(NLines) {
    line(
      (startX + offX * i, startY + 1),
      (startX + offX * i, startY + 6.5 * segLen),
      stroke: THICK_STYLE,
    )
    line((startX + offX * i, startY + segLen), "layer-a.south", mark: (
      end: ">",
    ))

    content(
      (startX + offX * i, startY),
      name: "line-label-" + str(i),
      [
        #set text(size: fontSizeSm)
        $x_(i + #i)^((a - 1))$
      ],
    )
  }
  content(
    (startX - 0.5 * offX, startY + 3.0 * segLen),
    (startX + 2.5 * offX, startY + 4.0 * segLen),
    name: "layer-dots",
    box(
      align(center)[
        #text(size: fontSize, "⋯")
      ],
      stroke: (black + 2pt),
      fill: rgb(225, 225, 225),
      radius: 20%,
      width: 100%,
      height: 100%,
      inset: 1em,
    ),
  )
  for i in range(NLines) {
    let p = (
      v => cetz.vector.add(v, (-1 * offX + i * offX - 0.0, -0.5)),
      "layer-dots.south",
    )
    let pC = (
      v => cetz.vector.add(v, (-1 * offX + i * offX, -0.0)),
      "layer-dots.south",
    )
    circle(
      pC,
      radius: 1em,
      stroke: SKINNY_ADD,
      fill: rgb(255, 255, 255),
      name: "circle-" + str(i),
    )
    content("circle-" + str(i), text(size: fontSizeSm, "+"))

    line(
      "layer-a.north",
      p,
      mark: (
        end: ">",
      ),
    )
    line(
      (v => cetz.vector.add(v, (-1 * offX + i * offX, 0)), "layer-dots.north"),
      "layer-b.south",
      mark: (
        end: ">",
      ),
    )

    let pC2 = (
      v => cetz.vector.add(v, (-1 * offX + i * offX, 4)),
      "layer-dots.north",
    )
    circle(
      pC2,
      radius: 1em,
      stroke: SKINNY_ADD,
      fill: rgb(255, 255, 255),
      name: "circle2-" + str(i),
    )
    content("circle2-" + str(i), text(size: fontSizeSm, "+"))
    line(
      "layer-b.north",
      (
        v => cetz.vector.add(v, (-1 * offX + i * offX - 0.28, 3.85)),
        "layer-dots.north",
      ),
      mark: (
        end: ">",
      ),
    )
  }
  content(
    (v => cetz.vector.add(v, (0, 0.7)), "layer-a.north"),
    box(
      [
        #set text(size: 1.5em)
        $y_i^((a)) = x_i^((a)) + s$
      ],
      //stroke: (black + 2pt),
      //radius: 20%,
      width: 10em,
      height: 2em,
      //inset: 1em,
    ),
  )
  content(
    (v => cetz.vector.add(v, (7.7, -0.2)), "layer-b.south"),
    box(
      [
        #set text(size: 1.5em)
        $y_(i + 2)^((b-1))$
      ],
      //stroke: (black + 2pt),
      //radius: 20%,
      width: 4em,
      height: 2em,
      //inset: 1em,
    ),
  )
  line(
    (v => cetz.vector.add(v, (6.7, -0.2)), "layer-b.south"),
    (v => cetz.vector.add(v, (5.0, -0.8)), "layer-b.south"),
    stroke: (
      dash: "dashed",
      paint: rgb(0, 0, 255),
    ),
    mark: (
      end: "stealth",
    ),
  )
  line(
    (v => cetz.vector.add(v, (1, 0.5)), "layer-a.north"),
    (v => cetz.vector.add(v, (2, 0.4)), "layer-a.north"),
    stroke: (
      dash: "dashed",
      paint: rgb(0, 0, 255),
    ),
    mark: (
      end: "stealth",
    ),
  )
})


