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

An evidence-backed course portfolio covering dual-port memory design, RTL
verification, synthesis, formal equivalence, physical implementation, worked
exercises, and a fully developed solution to the 2020 examination.

**Student:** Lương Hải Long — 22207056
**Program:** Electronics and Telecommunications
**Institution:** University of Science, Vietnam National University Ho Chi Minh City

## Engineering focus

The principal design is a parameterized true dual-port synchronous RAM. The
released configuration stores 16 words of 8 bits, uses one shared rising-edge
clock, registers both read outputs, and applies `READ_FIRST` behavior. A
same-address simultaneous dual write is explicitly prohibited by the interface
contract and monitored by the testbench.

<div align="center">
  <img src="assets/course-motion.svg" alt="Dual-port RAM verification sequence" width="100%">
</div>

## Run the public RTL check

Install Icarus Verilog and run these commands from the repository root.

```bash
cd projects/dual-port-ram
mkdir -p build
iverilog -g2012 -Wall -o build/ram_2port_tb rtl/ram_2port.v tb/ram_2port_tb.v
vvp build/ram_2port_tb
```

The expected final line is `RESULT: PASS - 12 checks passed.` The full
tool-flow guide, including the campus-only configuration boundary, is in
[`docs/REPRODUCIBILITY.md`](docs/REPRODUCIBILITY.md).

## Verified evidence

| Stage | Recorded result | Interpretation |
|---|---:|---|
| RTL simulation | 12/12 directed checks, 0 errors | Includes independent reads and cross-port `READ_FIRST` cases |
| Synthesis | 596 cells; 2,134.809647 cell-area units | Register-file implementation with no memory macro |
| Post-synthesis Formality | 160 passing, 0 failing | RTL and mapped implementation matched for the compared points |
| Post-route timing | +174.712677 ns setup; +0.053265 ns hold | Positive reported slack under the documented course setup |
| Post-PnR Formality | 160 passing, 0 failing | Logical equivalence maintained across the physical implementation boundary |

These figures describe one recorded laboratory run. They are not a foundry
signoff statement. The full ICV deck still reported 84 M1/VIA1 violations, and
extracted LVS was not available. See [Evidence boundaries](docs/EVIDENCE.md).

<div align="center">
  <img src="assets/dual-port-ram-layout.png" alt="Recorded ICC2 layout view for the dual-port RAM implementation" width="88%">
  <p><em>Recorded ICC2 layout view used as implementation evidence; it is not a full-deck DRC or extracted-LVS certificate.</em></p>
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

Versioned releases contain the assessed documents without burdening Git
history with large binary revisions:

- 69-page dual-port RAM project report;
- 10-minute English presentation and speaker script;
- complete ETC10122 exercise portfolio;
- worked 2020 examination solution;
- source snapshots for reproducibility where redistribution is permitted.

The [coursework release](https://github.com/lhlizdabezt/ETC10122-Electronic-IC-Design/releases/tag/v1.0.0) contains the submitted documents. The [latest release](https://github.com/lhlizdabezt/ETC10122-Electronic-IC-Design/releases/latest) provides the current code archive, the English semiconductor device report, and their SHA-256 manifest.

## Practical questions

**Where are the report, presentation, exercises, and worked examination?**
The [coursework index](coursework/README.md#download-the-assessed-documents) links directly to the released PDFs, slides, and speaker script.

**Why are some course files absent?** Lecturer materials, examination scans,
licensed EDA data, and other students' work are intentionally excluded. See
the [publication boundary](docs/COURSE_MAP.md).

**Is this a signoff-clean ASIC?** No. The repository records the successful
course flow and its limitations, including full-deck DRC and LVS boundaries.

## Citation and contact

Academic citation metadata is available in [`CITATION.cff`](CITATION.cff).
Project questions may be sent to
[22207056@student.hcmus.edu.vn](mailto:22207056@student.hcmus.edu.vn) or
[Luong Hai Long on LinkedIn](https://www.linkedin.com/in/lhlizdabezt).

## License

Student-authored source code is available under the [MIT License](LICENSE).
Course handouts, software, PDKs, and third-party materials are excluded; see
[`NOTICE.md`](NOTICE.md).
