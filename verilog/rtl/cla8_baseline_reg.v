// Registered baseline 8-bit CLA (same register structure as simd_adder8_reg, no SIMD_MODE):
// input D-FFs on a, b, cin; output D-FFs on sum, cout. Result appears 2 clock edges after the inputs.
module cla8_baseline_reg (
    input        clk,
    input  [7:0] a,
    input  [7:0] b,
    input        cin,
    output [7:0] sum,
    output       cout
);
    wire [7:0] a_q, b_q, s;
    wire       cin_q, co;
    dff #(8) ff_a   (.clk(clk), .d(a),   .q(a_q));     // input flops
    dff #(8) ff_b   (.clk(clk), .d(b),   .q(b_q));
    dff #(1) ff_cin (.clk(clk), .d(cin), .q(cin_q));
    cla8_baseline u (.a(a_q), .b(b_q), .cin(cin_q), .sum(s), .cout(co));
    dff #(8) ff_s   (.clk(clk), .d(s),   .q(sum));     // output flops
    dff #(1) ff_co  (.clk(clk), .d(co),  .q(cout));
endmodule
