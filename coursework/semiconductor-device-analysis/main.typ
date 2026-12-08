#set document(title: "Semiconductor Device and CMOS Timing Analysis")
#set page(paper: "a4", margin: (x: 20mm, top: 17mm, bottom: 17mm), numbering: "1")
#set text(font: "Times New Roman", size: 11pt, lang: "en", region: "US")
#set par(leading: 0.59em, spacing: 0.75em, justify: false)
#show heading: set block(above: 9pt, below: 5pt)
#show heading.where(level: 1): set text(size: 16pt)
#show heading.where(level: 2): set text(size: 12pt)
#set figure(gap: 5pt)

#let plot_pair(left, left_alt, right, right_alt, caption) = figure(
  grid(
    columns: (1fr, 1fr),
    gutter: 9pt,
    image("figures/" + left + ".png", width: 100%, alt: left_alt),
    image("figures/" + right + ".png", width: 100%, alt: right_alt),
  ),
  caption: caption,
)

#text(size: 21pt, weight: "bold")[Semiconductor Device and CMOS Timing Analysis]
#v(3pt)
ETC10122 Electronic Integrated Circuit Design · July 2026 coursework
#line(length: 100%, stroke: 0.7pt)
This edition summarizes 11 analyses from the student’s original derivations and LTspice captures. Equations are typeset and selected numerical results are recalculated. Figures preserve the plotted simulation output. The diode and hand-calculation results use the stated textbook models. They do not characterize fabricated devices.

= Abrupt Silicon Junctions

== 1. Reverse-Biased Depletion and Capacitance

The depletion calculation uses $T = 300 " K"$, $N_A = 5 times 10^15 " " "cm"^(-3)$, $N_D = 10^20 " " "cm"^(-3)$, $n_i = 1.45 times 10^10 " " "cm"^(-3)$, and $epsilon_("Si") = 1.04 times 10^(-12) " F/cm"$. The junction area is $100 " µm"^2$. Charge neutrality partitions the depletion region, and the depletion capacitance is inversely proportional to its width.

$ psi_0 = (k T)/q ln((N_A N_D)/n_i^2), quad
  W = sqrt((2 epsilon_("Si"))/q (1/N_A + 1/N_D) (psi_0 - V_A)). $
$ x_p = W N_D/(N_A + N_D), quad
  x_n = W N_A/(N_A + N_D), quad
  C_j = epsilon_("Si") A/W. $

#table(
  columns: (1fr, 1fr),
  align: (left, right),
  fill: (_, y) => if y == 0 { luma(235) },
  inset: 6pt,
  table.header([*Quantity*], [*Recalculated value*]),
  [Built-in potential], [$0.9161 " V"$],
  [p-side width at $V_A = -4 " V"$], [$1.1305 " µm"$],
  [n-side width at $V_A = -4 " V"$], [$5.65 times 10^(-5) " µm"$],
  [Total width at $V_A = -4 " V"$], [$1.1306 " µm"$],
  [Capacitance at $V_A = 0 " V"$], [$21.31 " fF"$],
  [Capacitance at $V_A = -4 " V"$], [$9.20 " fF"$],
)

Almost all depletion extends into the less heavily doped p region. The formal subatomic n-side width exposes the limit of the abrupt-junction, nondegenerate approximation at the stated donor density.

== 2. Minority-Carrier Diffusion Current

For the second analysis, $A = 10 " µm"^2$. Use $D_n = 20 " " "cm"^2/"s"$, $D_p = 10 " " "cm"^2/"s"$, $L_n = 10 " µm"$, and $L_p = 5 " µm"$. The equilibrium minority concentrations are $n_(p 0) = n_i^2/N_A$ and $p_(n 0) = n_i^2/N_D$.

$ I_s = q A ((D_n n_(p 0))/L_n + (D_p p_(n 0))/L_p)
  = 1.346 times 10^(-17) " A". $

Electron diffusion on the p side dominates the ideal current. The value describes the diffusion model and omits leakage mechanisms such as depletion-region generation and surface leakage.

#pagebreak()
= MOSFET DC Characteristics

== 3. Output Characteristics

The LTspice sweeps vary $V_("DS")$ over a 5 V range and step the magnitude of $V_("GS")$ from 1 to 5 V. The four drawn $W/L$ geometries are 10/10, 10/1, 1/10, and 1/1 in micrometers. Compare the current magnitudes at the same terminal bias. The curves show the transition from the linear region toward saturation as the drain bias increases. The plots preserve LTspice’s signed current and voltage axes.

#plot_pair(
  "nmos-output", "NMOS output sweep with positive drain bias and several stepped gate biases",
  "pmos-output", "PMOS output sweep with negative drain bias and several stepped gate biases",
  [Original LTspice output families for NMOS at $W/L = 10/1$ (left) and PMOS at $W/L = 10/10$ (right).],
)

== 4. Transfer Characteristics

The gate sweep repeats the four geometries while stepping the drain-bias magnitude from 1 to 5 V. The plots show the rapid rise in drain-current magnitude above threshold. A change in the drain bias can change the region of operation, so curves at different drain biases are not directly interchangeable for threshold or gain extraction.

#plot_pair(
  "nmos-transfer", "NMOS transfer sweep with several positive drain biases",
  "pmos-transfer", "PMOS transfer sweep with several negative drain biases",
  [Original LTspice transfer sweeps for NMOS at $W/L = 10/1$ (left) and PMOS at $W/L = 10/10$ (right).],
)

== 5. On-Resistance

For $W/L$ of 50/1, 10/1, 5/1, and 1/1, the simulation uses a 1 mV drain-bias magnitude to estimate $R_("on")$ near zero drain bias. Evaluate $abs(V_("DS")/I_D)$ within the on region. In the long-channel model, $R_("on") approx 1/(k' (W/L) abs(V_("ov")))$, so resistance falls as gate overdrive or channel width increases.

#plot_pair(
  "nmos-resistance", "NMOS on-resistance falls as positive gate bias increases",
  "pmos-resistance", "PMOS on-resistance falls as negative gate-bias magnitude increases",
  [Representative original LTspice resistance sweeps. The visible vertical scales differ across the two geometries and model polarities.],
)

#pagebreak()
= MOSFET Bias and Inverter Transfer

== 6. Saturation Headroom and Resistive Bias

With an 8 nm oxide and $mu_n = 450 " " "cm"^2/("V s")$, $C_("ox") = epsilon_("ox")/t_("ox") = 4.316 " fF/µm"^2$ and $k'_n = mu_n C_("ox") = 194.2 " µA/V"^2$. For $W/L = 10$ and $V_("Tn") = 0.7 " V"$, the long-channel model gives $V_("ov") = sqrt(2 I_D/(k'_n W/L)) = 10.147 " V"$ at 100 mA. Thus $V_("GS") = 10.847 " V"$ and the saturation boundary is $V_("DS") = 10.147 " V"$. These headroom values are a square-law extrapolation. The near-zero-$V_("DS")$ approximation gives $V_("GS") = 1.215 " V"$ for a 1 kΩ target.

== 7. Bias-Point Sensitivity in the 0.18 µm Example

The aspect ratio and specified oxide capacitance give $beta_n = k'_n W/L = 4.30 " mA/V"^2$. For the 100 µA saturation boundary, $V_("GS") = 0.7157 " V"$ and $V_("DS") = 0.2157 " V"$. At the same gate bias, the 50 µA root in the linear region is $V_("DS") = 0.0632 " V"$. The larger mathematical root lies outside the linear-region assumption.

At $V_("DS") = 0.30 " V"$, substituting $V_("GS") = 0.69$, $0.70$, and $0.71 " V"$ in the no-channel-length-modulation square law gives currents of 77.615, 86.000, and 94.815 µA. The resulting changes from the nominal bias are −8.385 and +8.815 µA.

== 8. CMOS Inverter Switching and Transistor Sizing

The hand model uses $V_("DD") = 3.3 " V"$, $V_("Tn") = abs(V_("Tp")) = 0.7 " V"$, and $beta_n/beta_p = 1.1/0.8$. Equating the saturation currents at $V_("in") = V_("out")$ gives

$ V_M = (V_("DD") - abs(V_("Tp")) + r V_("Tn"))/(1 + r), quad
  r = sqrt(beta_n/beta_p). $

The ideal midpoint is 1.575 V. Solving for unit-magnitude negative gain in the appropriate piecewise-current regions gives $V_("IL") = 1.314 " V"$ and $V_("IH") = 1.788 " V"$. The original LTspice midpoint readings are about 1.56 V before resizing and 1.65 V after. With equal-magnitude threshold voltages, setting $beta_p = beta_n$ centers the model. At $(W/L)_n = 10$, this requires $(W/L)_p = 22$.

#plot_pair(
  "inverter-original", "Unbalanced CMOS inverter voltage transfer curve with its crossing below mid-supply",
  "inverter-balanced", "Resized CMOS inverter voltage transfer curve with its crossing centered near mid-supply",
  [Original 3.3 V LTspice voltage transfer curves before (left) and after (right) balancing the pull-up and pull-down strengths.],
)

#pagebreak()
= CMOS Logic and Timing

== 9. Two-Input NAND and NOR Transfer

Applying the inverter midpoint equation to series and parallel effective strengths at 3.3 V gives 1.898 V for NAND2 and 1.268 V for NOR2. The hand approximation treats tied inputs as one equivalent input. It halves the strength of the series devices and doubles the strength of the parallel devices, neglecting body effect. The original LTspice captures use a 5 V supply and sweep one input with the other held high for NAND2 or low for NOR2. Figure 5 shows those separate simulation conditions.

#plot_pair(
  "nand-transfer", "LTspice NAND2 schematic and transfer curve with input B fixed high",
  "nor-transfer", "LTspice NOR2 schematic and transfer curve with input B fixed low",
  [Original NAND2 (left) and NOR2 (right) LTspice setups and voltage transfer curves.],
)

== 10. CMOS Inverter Capacitance and Switching Estimate

The notebook uses $beta_n = 250 " µA/V"^2$, $beta_p = 770 " µA/V"^2$, $V_("Tn") = 0.7 " V"$, and $abs(V_("Tp")) = 0.8 " V"$ at 5 V. The original parameter table groups the strength coefficients under device column headings that conflict with their n and p subscripts. Following the notebook’s column assignment gives $V_M = 2.930 " V"$. Following the coefficient subscripts gives 2.253 V with the same geometry and thresholds.

Using the notebook’s overlap, depletion, and wire model gives 30.98 fF of internal load, 12.65 and 17.71 fF for the input gate capacitances, and 5.755 fF of wire capacitance. Using the specified fanout of three gives $C_("out") = 127.815 " fF"$. The notebook's loading subtotal used a fanout of two.

$ R_n = 1/(beta_n (V_("DD") - V_("Tn"))) = 930.2 " Ω", quad
  R_p = 1/(beta_p (V_("DD") - abs(V_("Tp")))) = 309.2 " Ω". $

Integrating $C_("out") dif V/I(V)$ over the two regions, with an ideal step input and constant equivalent load, gives a 90–10% fall time of 342.2 ps and a 10–90% rise time of 114.7 ps. The reciprocal of their sum is 2.19 GHz under the model. The calculation estimates switching time and does not establish a maximum usable clock frequency.

== 11. Setup and Hold Slack

The path analysis assumes a 15 ns clock period. From the clock source to the capture D pin, the launch-clock route, clock-to-Q, interconnect, inverter, and final wire give 26 ns maximum and 18 ns minimum. The capture-clock route totals 9 ns minimum and 15 ns maximum, so its earliest next edge arrives at $15 + 9 = 24 " ns"$.

$ "Setup slack" = (24 - 4) " ns" - 26 " ns" = -6 " ns". $
$ "Hold slack" = 18 " ns" - (15 + 2) " ns" = +1 " ns". $

The path violates setup and meets hold for the stated period. The setup-only minimum period is 21 ns under the same fixed path delays.
