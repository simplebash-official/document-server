// Advance Receipt — plain example. Input contract: the sibling .schema.json (worked example in the
// sibling .json). The slip a customer gets when they pay money before a bill exists, on an A5
// sheet or a 58/80 mm roll (`paper`). Money held is liability, not a sale: the slip says so.
#import "../lib/money.typ": format-money

#let data = sys.inputs
#let thermal = data.paper != "a5"

#set document(title: "Advance receipt " + data.advanceNumber)
#set page(..if thermal {
  (width: (if data.paper == "thermal-58" { 58 } else { 80 }) * 1mm, height: auto, margin: (x: 2mm, y: 4mm))
} else {
  (paper: "a5", margin: 12mm)
})
#set text(font: ("Noto Sans", "Noto Sans Sinhala"), size: if thermal { 8pt } else { 9.5pt })

#let row(label, value) = grid(columns: (1fr, auto), align: (left, right), label, value)
#let shown(key) = data.at(key, default: "") != ""

#align(center)[
  #text(size: 12pt, strong(data.shopTradingName)) \
  #for line in data.shopAddressLines [#line \ ]
  #if shown("shopPrimaryPhone") [Tel: #data.shopPrimaryPhone]
]
#line(length: 100%)
#align(center)[
  #text(size: 13pt, strong[ADVANCE RECEIPT]) \
  #text(size: 11pt, strong(data.advanceNumber))
]
#v(4pt)
#row[Received][#data.receivedOn · #data.receivedAt]
#row[Customer][#data.customerName]
#if shown("jobTicketNumber") [#row[For job][#data.jobTicketNumber]]
#row[Paid by][#data.methodLabel#if shown("reference") [ (#data.reference)]]
#row[Taken by][#data.receivedByName]
#if shown("note") [#v(2pt) #text(size: 0.9em)[#data.note]]
#v(4pt)
#line(length: 100%, stroke: 0.5pt)
#row(strong[Advance received], strong(format-money(data.amountCents)))
#if data.usedCents > 0 [#row[Used on bills][#format-money(data.usedCents)]]
#for s in data.settlements [
  #row[#s.kindLabel · #s.date #s.time][#format-money(s.amountCents)]
]
#line(length: 100%, stroke: 0.5pt)
#row(strong[Still held for you], strong(format-money(data.heldCents)))
#v(6pt)
#text(size: 0.85em)[This is money paid in advance, not a sale. It is taken off your bill when the work is billed.]
