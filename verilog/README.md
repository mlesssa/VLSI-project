# Verilog (Part III): Melissa Pereira, 2025112001

- `rtl/`: all design sources (cla4, simd_adder8, cla8_baseline, dff and the registered versions cla4_reg, simd_adder8_reg, cla8_baseline_reg).
- `tb/`: self-checking testbenches (`tb_cla4`: all 512 inputs of the 4-bit CLA; `tb_simd8`: all 2^17 inputs in both SIMD modes plus the baseline; `tb_reg`: registered versions and 2-cycle latency).
- `wave/`: annotated GTKWave testbench (`tb_wave.v`), save files and screenshots.
- `synth/`: Yosys post-synthesis analysis (`run_yosys.sh`, stats, gate-level and Xilinx netlists).
- `fpga/`: exactly what was loaded in Vivado for the Boolean board (XC7S50):
  `cla4_top.v` (Part I top), `simd_top.v` (Part II top), `fpga_top.v` (shared board logic), `constr/*.xdc`,
  The full Vivado source packages are `../fpga/CLA4_Boolean.zip` and `../fpga/SIMD_Boolean.zip` (9 files in src/ + 1 xdc each). Add the `rtl/` files plus the top and xdc to a new RTL project, set the top, generate the bitstream. The `rtl/` files are identical to the ones in those zips.

Run a test (from `verilog/`): `iverilog -g2005 -o t.vvp rtl/*.v tb/tb_simd8.v && vvp t.vvp` (use `tb/tb_cla4.v` or `tb/tb_reg.v` for the other tests; a `tb_*.vcd` file is written in the current folder)
