<div align="center">
  <img src="assets/course-hero.svg" alt="ETC10122 Electronic Integrated Circuit Design" width="100%">
</div>

<div align="center">

[![Release](https://img.shields.io/github/v/release/lhlizdabezt/ETC10122-Electronic-IC-Design?style=flat-square&color=5e6ad2)](https://github.com/lhlizdabezt/ETC10122-Electronic-IC-Design/releases/latest)
[![RTL verification](https://github.com/lhlizdabezt/ETC10122-Electronic-IC-Design/actions/workflows/rtl-verification.yml/badge.svg)](https://github.com/lhlizdabezt/ETC10122-Electronic-IC-Design/actions/workflows/rtl-verification.yml)
[![License](https://img.shields.io/github/license/lhlizdabezt/ETC10122-Electronic-IC-Design?style=flat-square&color=5e6ad2)](LICENSE)
![Verilog](https://img.shields.io/badge/RTL-Verilog-5e6ad2?style=flat-square)
![Course](https://img.shields.io/badge/Course-ETC10122-202124?style=flat-square)

</div>

# ETC10122 — Electronic Integrated Circuit Design

Luong Hai Long and [three teammates](NOTICE.md) implemented a 16-word, 8-bit dual-port RAM in Verilog. Both ports share a rising-edge clock. A read returns the previous word if either port writes that address on the same edge. Disabling a read holds its output. Reset clears the output registers while preserving the array.

The team simulated the RTL, synthesized the design, checked logical equivalence, and routed the layout. The [semiconductor exercises](#semiconductor-device-and-cmos-timing-analysis) use LTspice to examine MOSFETs and CMOS timing.

<div align="center">
  <img src="assets/course-motion.svg" alt="The RAM passed 12 directed checks and 4,032 valid RTL cases. Physical verification found 84 design rule violations." width="100%">
</div>

## Run the public RTL check

Install Icarus Verilog and run these commands from the repository root.

```bash
cd projects/dual-port-ram
mkdir -p build
iverilog -g2012 -Wall -o build/ram_2port_tb rtl/ram_2port.v tb/ram_2port_tb.v
vvp build/ram_2port_tb
```

The expected result is `RESULT: PASS - 12 checks passed.` The [reproduction guide](docs/REPRODUCIBILITY.md) explains which steps require the campus tools.

### Supplemental RTL simulation

Run these commands from the same project directory as the first test.

```bash
iverilog -g2012 -Wall -s ram_sweep -o build/ram_sweep rtl/ram_2port.v tb/ram_sweep.sv
vvp build/ram_sweep
```

The [SystemVerilog sweep](projects/dual-port-ram/tb/ram_sweep.sv) covers 256 address pairs and 16 combinations of read and write enables per pair. Of the 4,096 cases, 64 would write to the same word from both ports. The interface forbids these collisions. The test compares both outputs with a reference memory in each of the **4,032 legal cases**, pulses reset between clock edges, and reads back all 16 words through both ports.

The sweep uses one deterministic sequence of data values. It supplements the 12 directed course checks and does not cover all memory states.

### What happens to a pending write during reset?

The reset signal clears the two read outputs and blocks writes. The [SystemVerilog test](projects/dual-port-ram/tb/ram_reset.sv) first writes `A0` and `50` to addresses `0` and `F`. Both ports then try to overwrite those words while reset is high. After reset, the original values return on the next enabled read.

[![Sampled outputs in the first trial. Both ports clear before the next rising edge and return A0 and 50 on readback.](assets/ram-reset.png)](docs/ram-reset.pdf)

The test passed all 16 trials in RTL simulation. Each address appeared once on port A and once on port B during the attempted writes. [Reproduce the trace](docs/REPRODUCIBILITY.md#reset-across-a-rising-edge) or read the [one-page timing note](docs/ram-reset.pdf).

## Course results

| Stage | Recorded result | Interpretation |
|---|---:|---|
| RTL simulation | 12/12 directed checks, 0 errors | Includes independent reads and cross-port `READ_FIRST` cases |
| Synthesis | 596 cells, 2,134.81 cell-area units | Register-file implementation with no memory macro |
| Post-synthesis Formality | 160 passing, 0 failing | RTL and mapped implementation matched for the compared points |
| Post-route timing | +174.712677 ns setup, +0.053265 ns hold | Positive reported slack under the documented course setup |
| Post-PnR Formality | 160 passing, 0 failing | Logical equivalence maintained across the physical implementation boundary |

The recorded course run left 84 M1/VIA1 violations in the full IC Validator design rule check. Layout versus schematic (LVS) verification with an extracted netlist remains open. See [Evidence boundaries](docs/EVIDENCE.md).

<div align="center">
  <img src="assets/dual-port-ram-layout.png" alt="Recorded ICC2 layout view for the dual-port RAM implementation" width="88%">
  <p><em>IC Compiler II layout of the RAM implementation. The full design rule check still reported 84 violations.</em></p>
</div>

## Repository map

| Path | Purpose |
|---|---|
| [`projects/dual-port-ram`](projects/dual-port-ram) | Current RTL, self-checking testbench, constraints, and portable Synopsys handoff scripts |
| [`coursework`](coursework) | Release index for the exercise set, worked 2020 exam, report, presentation, and speaker script |
| [`docs/COURSE_MAP.md`](docs/COURSE_MAP.md) | Mapping from the private course archive to the material that may be published |
| [`docs/REPRODUCIBILITY.md`](docs/REPRODUCIBILITY.md) | EDA Playground and campus-tool execution guide |
| [`docs/EVIDENCE.md`](docs/EVIDENCE.md) | Verified measurements, limitations, and claim boundaries |

## Design and verification flow

```mermaid
flowchart LR
    A[Interface contract] --> B[Verilog RTL]
    B --> C[Self-checking simulation]
    C --> D[Design Compiler]
    D --> E[Formality]
    E --> F[ICC2 implementation]
    F --> G[Scoped physical checks]
```

## Semiconductor device and CMOS timing analysis

The [English coursework edition](coursework/semiconductor-device-analysis) covers 11 analyses of silicon junctions, MOSFET characteristics, CMOS inverter and gate transfer curves, and setup and hold timing. It includes the [four-page PDF](coursework/semiconductor-device-analysis/Semiconductor_Device_and_CMOS_Timing_Analysis.pdf), editable Typst, 10 original LTspice plot views, and a numerical check script.

![LTspice voltage transfer curve of a resized 3.3 V CMOS inverter, centered near 1.65 V](coursework/semiconductor-device-analysis/figures/inverter-balanced.png)

## Released coursework

- 69-page dual-port RAM project report
- 10-minute English presentation and speaker script
- complete ETC10122 exercise portfolio
- worked 2020 examination solution
- source snapshots for reproducibility where redistribution is permitted

The [coursework release](https://github.com/lhlizdabezt/ETC10122-Electronic-IC-Design/releases/tag/v1.0.0) contains the submitted documents. The [latest release](https://github.com/lhlizdabezt/ETC10122-Electronic-IC-Design/releases/latest) provides the current code archive, the simulation log, reset trace and timing note, the English semiconductor device report, presentation notes in PDF and DOCX, and SHA-256 checksums.

## Practical questions

**Where are the report, presentation, exercises, and worked examination?**
The [coursework index](coursework/README.md#download-the-assessed-documents) links directly to the released PDFs, slides, and speaker script.

**Why are some course files absent?** Lecturer materials, examination scans,
licensed EDA data, and other students' work are intentionally excluded. See
the [publication boundary](docs/COURSE_MAP.md).

**Did the layout pass physical verification?** No. Timing met the course constraints, but the full design rule check reported 84 violations. Extracted-netlist LVS remains open.

## Citation and contact

Academic citation metadata is available in [`CITATION.cff`](CITATION.cff).
Project questions may be sent to
[22207056@student.hcmus.edu.vn](mailto:22207056@student.hcmus.edu.vn) or
[Luong Hai Long on LinkedIn](https://www.linkedin.com/in/lhlizdabezt).

## License

Student-authored source code is available under the [MIT License](LICENSE).
The [distribution notice](NOTICE.md) lists exclusions for course handouts, software, process design kits, and other third-party materials.
