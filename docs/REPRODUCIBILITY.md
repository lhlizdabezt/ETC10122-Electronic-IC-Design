# Reproducibility guide

## 1. Inspect the design contract

Read [`../projects/dual-port-ram/README.md`](../projects/dual-port-ram/README.md)
before changing RTL or stimuli. In particular, preserve registered reads,
`READ_FIRST` behavior, output-only reset, and the prohibition on simultaneous
same-address writes.

## 2. Run portable RTL verification

Use EDA Playground or an installed Verilog simulator. The testbench is
self-checking and expects 12 completed checks with zero errors.

### Supplemental simulation

The [additional RTL check](../README.md#supplemental-rtl-simulation) runs in Icarus Verilog and in GitHub Actions. It was added after the course assessment. Keep its results separate from the original directed simulations and the campus timing reports.

### Reset across a rising edge

Run these commands from `projects/dual-port-ram`. The testbench writes a CSV file in the local build directory.

```bash
mkdir -p build
iverilog -g2012 -Wall -s ram_reset -o build/ram_reset rtl/ram_2port.v tb/ram_reset.sv
vvp build/ram_reset
diff -u ../../docs/ram-reset.csv build/ram-reset.csv
```

A passing run reports 16 reset trials with six comparisons per trial. Each comparison checks both outputs. The [CSV](ram-reset.csv) records the first trial. The `diff` command prints nothing on a match. If the outputs remain nonzero at 32 ns, inspect the asynchronous reset sensitivity. If the outputs show `5F` and `AF` at 56 ns, inspect the reset priority over writes.

To rebuild the [timing note](ram-reset.pdf) and its preview with Typst, run the following commands from the repository root.

```bash
typst compile --ignore-system-fonts --creation-timestamp 1797724800 docs/ram-reset.typ docs/ram-reset.pdf
typst compile --ignore-system-fonts --input view=figure --ppi 192 docs/ram-reset.typ assets/ram-reset.png
```

## 3. Configure the authorized campus environment

Copy the technology template to a local, untracked configuration and supply
only paths licensed to you. Do not commit `.db`, `.ndm`, GDS, rule decks, or
standard-cell models.

## 4. Execute one stage at a time

Run VCS, Design Compiler, Formality, ICC2, and physical verification in that
order. Stop after each stage to inspect warnings, timing, compare points, and
generated artifacts. A successful command is not by itself evidence of a clean
design.

## 5. Report with scoped language

Record tool version, library corner, constraints, input hashes, and exact log
lines. Distinguish ICC2 legality and route checks from full-deck DRC, and
distinguish Formality from extracted LVS.
