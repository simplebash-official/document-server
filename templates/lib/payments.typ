// The dated list of payments a bill prints. Fed by `payments` in the invoice payload:
// each entry is { kind: "payment" | "advance" | "refund", date, time, methodLabel,
// amountCents, reference (string | none), balanceAfterCents (integer | none) }, oldest first.
// A bill with no payments (a free sale) prints nothing.

#import "money.typ": format-money

#let _signed(p) = (if p.at("kind", default: "payment") == "refund" { "-" } else { "" }) + format-money(p.at("amountCents", default: 0))

#let _reference(p) = {
  let r = p.at("reference", default: none)
  if r == none { "" } else { r }
}

/// Two lines per payment, for a narrow thermal roll: date, time and amount, then how it was paid.
#let payments-compact(payments, size: 8pt) = {
  if payments.len() > 0 {
    for p in payments {
      grid(
        columns: (1fr, auto),
        align: (left, right),
        text(size: size)[#p.at("date", default: "") #p.at("time", default: "")],
        text(size: size, weight: "bold")[#_signed(p)],
      )
      let ref = _reference(p)
      text(size: size - 1pt)[#if p.at("kind", default: "payment") == "refund" [Refund · ]#p.at("methodLabel", default: "")#if ref != "" [ · #ref]]
      v(3pt)
    }
  }
}

/// A table for an A4 page: date, time, how it was paid, reference, amount and what the bill
/// still needed afterwards.
#let payments-table(payments, size: 8.5pt, muted: luma(110), rule: luma(210), accent: black) = {
  if payments.len() > 0 {
    let cell(body, align: left, weight: "regular", fill: black) = table.cell(align: align + horizon, text(size: size, weight: weight, fill: fill)[#body])
    block(breakable: false, width: 100%)[
      #text(size: size + 1pt, weight: "bold", fill: accent)[Payments received]
      #v(3pt)
      #table(
        columns: (auto, auto, 1fr, auto, auto, auto),
        inset: (x: 5pt, y: 4pt),
        stroke: (x: none, y: 0.5pt + rule),
        table.header(
          cell("Date", fill: muted, weight: "bold"),
          cell("Time", fill: muted, weight: "bold"),
          cell("Method", fill: muted, weight: "bold"),
          cell("Reference", fill: muted, weight: "bold"),
          cell("Amount", align: right, fill: muted, weight: "bold"),
          cell("Balance", align: right, fill: muted, weight: "bold"),
        ),
        ..for p in payments {
          let balance = p.at("balanceAfterCents", default: none)
          (
            cell(p.at("date", default: "")),
            cell(p.at("time", default: "")),
            cell[#if p.at("kind", default: "payment") == "refund" [Refund · ]#p.at("methodLabel", default: "")],
            cell(_reference(p), fill: muted),
            cell(_signed(p), align: right, weight: "bold"),
            cell(if balance == none { "" } else { format-money(balance) }, align: right, fill: muted),
          )
        },
      )
    ]
  }
}
