# VLSI Course Project: Melissa Pereira, 2025112001

This folder has my report and all the files behind it.

- Part I: 4-bit carry look-ahead (CLA) adder
- Part II: 8-bit adder that can work as one 8-bit adder or two 4-bit adders (SIMD)
- Part III: Verilog code and FPGA

Technology: 180 nm, 1.8 V. Layout tech file: `SCN6M_DEEP.09.tech27`.

## What is in each folder

| Folder / file | What it has |
|---|---|
| `Melissa_Pereira_2025112001.pdf` | The report |
| `magic/part1/` | Layouts for Part I (each cell and the full circuit `cla4_top.mag`) |
| `magic/part2/` | Layouts for Part II (carry-gating cell and the two 8-bit chips) |
| `spice/part1_prelayout/` | ngspice files for the schematic (each block and the full circuit) |
| `spice/part1_postlayout/` | The same ngspice files, but using the layout netlists |
| `spice/part2/` | ngspice files for Part II |
| `spice/gtkwave/` | Simulation results saved to view in GTKWave |
| `verilog/` | Verilog code (`rtl/`), testbenches (`tb/`), waveform files (`wave/`) |
| `fpga/` | FPGA files: Vivado projects (zip), bitstreams, photos, Vivado screenshots |
| `images/` | Pictures used in the report (layout screenshots and waveforms) |

## How to run things

- Layout: go into `magic/part1` (or `part2`) and run `magic -T SCN6M_DEEP.09.tech27 cla4_top.mag`
- ngspice: go into `spice/part1_prelayout` and run `ngspice -b dff_clkq.cir` (same for the other files). For Part II, run from `spice/part2`.
- Verilog: go into `verilog` and run `iverilog -g2005 -o t.vvp rtl/*.v tb/tb_cla4.v && vvp t.vvp` (use `tb_simd8.v` or `tb_reg.v` for the other tests)
- FPGA: see `fpga/README.md`
