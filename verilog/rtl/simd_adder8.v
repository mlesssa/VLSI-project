// SIMD-reconfigurable 8-bit adder built from two cla4 instances.
//   simd_mode = 0 : single 8-bit adder, cout0 ripples into CLA1.
//   simd_mode = 1 : dual 4-bit adders; inter-block carry forced to 0.
// cin feeds the low CLA only. cout_lo = carry out of low nibble (CLA0),
// cout = carry out of CLA1 (carry out of the 8-bit sum in mode 0,
// of the upper nibble in mode 1).
module simd_adder8 (
    input  [7:0] a,
    input  [7:0] b,
    input        cin,
    input        simd_mode,
    output [7:0] sum,
    output       cout_lo,
    output       cout
);
    wire c_mid;
    wire c_gated = c_mid & ~simd_mode;   // carry-gating cell

    cla4 cla0 (.a(a[3:0]), .b(b[3:0]), .cin(cin),     .sum(sum[3:0]), .cout(c_mid));
    cla4 cla1 (.a(a[7:4]), .b(b[7:4]), .cin(c_gated), .sum(sum[7:4]), .cout(cout));
    assign cout_lo = c_mid;
endmodule
