#!/bin/bash
# Synthesis analysis with Yosys: (1) generic gate-level, (2) Xilinx 7-series (Boolean board, XC7S50)
cd "$(dirname "$0")"
RTL=../rtl
for top in cla4 simd_adder8 cla8_baseline cla4_reg simd_adder8_reg; do
  yosys -q -l log_generic_$top.txt -p "read_verilog $RTL/*.v; hierarchy -top $top; synth -flatten -top $top; abc -g AND,NAND,OR,NOR,XOR,XNOR,MUX; opt_clean; tee -o stat_generic_$top.txt stat; write_verilog -noattr gate_$top.v"
  yosys -q -l log_xilinx_$top.txt -p "read_verilog $RTL/*.v; hierarchy -top $top; synth_xilinx -family xc7 -flatten -top $top; tee -o stat_xilinx_$top.txt stat; write_verilog -noattr xil_$top.v"
done
