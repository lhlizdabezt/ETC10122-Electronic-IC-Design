#let preview = sys.inputs.at("view", default: "page") == "figure"
#let ink = rgb("#102e40")
#let teal = rgb("#006b60")
#let paper = rgb("#eef5f5")
#let amber = rgb("#fff2d8")
#let rows = csv("ram-reset.csv").slice(1)
#assert(rows.len() == 6)
#assert(rows.map(r => r.at(0)) == ("26", "32", "36", "46", "56", "66"))
#set document(title: "Dual-port RAM | Reset and memory retention", author: "Luong Hai Long")
#set page(paper: "a4", margin: if preview { 13pt } else { 21mm }, height: if preview { auto } else { 297mm }, fill: white)
#set text(font: "Libertinus Serif", size: 11.7pt, fill: ink, lang: "en", region: "US")
#set par(leading: .6em, spacing: .85em)
#let mono(s) = text(font: "DejaVu Sans Mono", size: if preview { 12pt } else { 10pt }, s)
#let label(s) = text(size: 10pt, weight: "bold", fill: teal, tracking: 0.65pt, s)
#let sub(s) = block(above: 17pt, below: 9pt, text(size: 15pt, weight: "bold", s))

#let trace() = {
  let pair(row, k) = mono(upper(row.at(k) + " / " + row.at(k + 1)))
  set text(size: if preview { 14pt } else { 11pt })
  table(
    columns: (auto, 1fr, auto, auto, auto, auto, auto),
    align: (center, left, center, center, center, center, center),
    stroke: none,
    inset: (x: 6pt, y: 9pt),
    fill: (x, y) => if y == 0 { ink } else if y in (2, 3) { amber } else if y >= 5 { rgb("#d9f1ea") } else { paper },
    table.header(..("Time (ns)", "Event", "Reset", "WE", "RE", "Addr. A / B", "Output A / B").map(s => text(weight: "bold", fill: white, s))),
    ..rows.map(row => (
      row.at(0), row.at(1), row.at(2), row.at(5), row.at(6), pair(row, 3), pair(row, 9)
    )).flatten()
  )
}

#if preview [
  #text(weight: "bold", size: 20pt)[Both outputs clear before the next rising edge]
  #v(2pt)
  #trace()
  #text(size: 13pt)[WE and RE apply to both ports. Addresses and outputs are hexadecimal.]
] else [
  #label("DIGITAL IC DESIGN    /    ETC10122") #h(1fr) #label("RTL SIMULATION")
  #line(length: 100%, stroke: 0.7pt + teal)
  #text(size: 25pt, weight: "bold")[Does reset erase the stored words?]

  The 16 × 8-bit dual-port RAM clears both read outputs as soon as reset rises. It ignores write requests while reset stays high. The first enabled read after reset returns the original data.

  #sub("Timing of the first trial")
  The shared clock has a period of 10~ns. Port A writes `A0` to address `0` and port B writes `50` to address `F` at 15~ns. The first sample below follows the read at 25~ns. The testbench then drives `5F` and `AF` and asserts reset at 31~ns.

  #trace()
  #text(size: 10.6pt)[*Table 1.* Each row shows a sample time in nanoseconds. The write enable (WE) and read enable (RE) apply to both ports. Addresses, data, and outputs use hexadecimal notation.]

  #sub("What the samples establish")
  At 32~ns, both outputs have cleared even though the next rising clock edge is at 35~ns. Both write enables are high at that edge. The 36~ns sample confirms that reset still holds both outputs at zero.

  The testbench releases reset at 41~ns. With reads disabled, both outputs remain zero at 46~ns. The read at 55~ns returns the original words. At 65~ns the ports exchange addresses and read the same words in reverse order.

  #sub("Coverage and limits")
  The test pairs address $a$ with $15 - a$ for each integer $a$ from 0 through 15. Each port therefore targets all 16 addresses, with no simultaneous writes to the same address. All 96 comparisons of the two outputs passed in Icarus Verilog 12.0.

  The simulation uses ideal digital inputs. Physical reset recovery and removal timing require separate analysis. The course implementation still has 84 unresolved design rule violations.

  #v(1fr)
  #line(length: 100%, stroke: 0.55pt + teal)
  #text(size: 10pt)[Luong Hai Long  /  Supplemental verification #h(1fr) #link("https://github.com/lhlizdabezt/ETC10122-Electronic-IC-Design/blob/v1.0.8/projects/dual-port-ram/tb/ram_reset.sv")[#underline[SystemVerilog testbench]]]
]
