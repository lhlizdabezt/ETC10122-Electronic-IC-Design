# Semiconductor Device and CMOS Timing Analysis

The English edition condenses 11 analyses from the July 2026 ETC10122 submission. It covers abrupt silicon junctions, NMOS and PMOS sweeps, resistive bias, CMOS transfer curves, switched-load estimates, and register-to-register setup and hold. It pairs recalculated results with 10 cropped views of the student's LTspice work.

![LTspice voltage transfer curve for the CMOS inverter with balanced drive strengths](figures/inverter-balanced.png)

The transfer curve places the switching point near 1.65 V on a 3.3 V supply after sizing the PMOS to balance the NMOS drive strength.

## Read and rebuild

1. Open the [four-page report](Semiconductor_Device_and_CMOS_Timing_Analysis.pdf).
2. From this directory, run `typst compile --pdf-standard a-2u main.typ Semiconductor_Device_and_CMOS_Timing_Analysis.pdf` to regenerate the PDF.
3. Run `python check_calculations.py` with Python 3 to check the rounded analytic results. The script uses the standard library.

## Evidence and scope

| Analyses | Evidence in this edition |
| --- | --- |
| 1–2 | Recalculated depletion width, capacitance, and diffusion current using the coursework's room-temperature assumptions. |
| 3–5 | Cropped LTspice output, transfer, and low-drain-bias on-resistance captures. The dark waveform background and signed axes follow the original traces. |
| 6–8 | Long-channel bias calculations and the original inverter transfer curves before and after resizing. |
| 9–11 | NAND2 and NOR2 transfer captures, a modeled switching estimate using the stated fanout, and a path-level setup and hold check. |

The report includes the student's derivations and simulation captures in condensed form. It distinguishes ideal square-law calculations from archived LTspice curves. It also explains the different NAND/NOR bias setups and the two possible readings of the ambiguous inverter parameter table. The package contains no faculty-authored question pages, technology libraries, or device model files. The screenshots document the recorded runs and do not provide a runnable simulation deck.
