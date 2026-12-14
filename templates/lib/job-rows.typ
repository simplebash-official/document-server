// The rows of an itemised repair or print job, printed under its bill line: one per service or
// item (`item.jobItems`), each with its own discount and, where the design prints them, its own
// warranty. A line without `jobItems` draws nothing. Shared so every design lays them out alike.

/// The warranties that belong to the line itself rather than to one of its rows.
#let line-level-warranties(item) = {
  let keys = if "jobItems" in item { item.jobItems.map(row => row.key) } else { () }
  item
    .at("warranties", default: ())
    .filter(w => not ("jobItemKey" in w and keys.contains(w.jobItemKey)))
}

/// Draws the rows of `item`. `money` formats integer cents; `warranty` draws one warranty under
/// its row (pass `none` in a design that prints no warranties).
#let job-rows(item, money: none, size: 8pt, fill: black, rule: black, warranty: none) = {
  if "jobItems" not in item { return }
  block(
    above: 4pt,
    below: 4pt,
    width: 100%,
    inset: (left: 2mm, y: 0.6mm),
    stroke: (left: 0.6pt + rule),
    {
      set text(size: size, fill: fill, weight: "regular", style: "normal", tracking: 0pt)
      set par(leading: 0.45em, spacing: 0.45em)
      set block(spacing: 0pt)
      for (index, row) in item.jobItems.enumerate() {
        let cells = (align(left, row.description), align(right, money(row.quantity * row.unitPriceCents)))
        if row.quantity > 1 {
          cells += (align(left)[#row.quantity × #money(row.unitPriceCents)], [])
        }
        if row.discountCents > 0 {
          cells += (align(left)[↳ Discount], align(right)[-#money(row.discountCents)])
        }
        // A row never splits from its own quantity, discount or warranty.
        block(above: if index == 0 { 0pt } else { 5pt }, breakable: false, width: 100%, {
          grid(columns: (1fr, auto), column-gutter: 2mm, row-gutter: 3.5pt, ..cells)
          if warranty != none {
            for w in item.at("warranties", default: ()) {
              if "jobItemKey" in w and w.jobItemKey == row.key { block(above: 3.5pt, warranty(w)) }
            }
          }
        })
      }
    },
  )
}
