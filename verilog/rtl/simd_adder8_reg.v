// Registered SIMD 8-bit adder (same register structure as cla4_reg):
// input D-FFs on a, b, cin, simd_mode; output D-FFs on sum, cout_lo, cout.
module simd_adder8_reg (
    input        clk,
    input  [7:0] a,
    input  [7:0] b,
    input        cin,
    input        simd_mode,
    output [7:0] sum,
    output       cout_lo,
    output       cout
);
    wire [7:0] a_q, b_q, s;
    wire       cin_q, mode_q, col, co;
    dff #(8) ff_a    (.clk(clk), .d(a),         .q(a_q));      // input flops
    dff #(8) ff_b    (.clk(clk), .d(b),         .q(b_q));
    dff #(1) ff_cin  (.clk(clk), .d(cin),       .q(cin_q));
    dff #(1) ff_mode (.clk(clk), .d(simd_mode), .q(mode_q));
    simd_adder8 u (.a(a_q), .b(b_q), .cin(cin_q), .simd_mode(mode_q),
                   .sum(s), .cout_lo(col), .cout(co));
    dff #(8) ff_s    (.clk(clk), .d(s),         .q(sum));      // output flops
    dff #(1) ff_col  (.clk(clk), .d(col),       .q(cout_lo));
    dff #(1) ff_co   (.clk(clk), .d(co),        .q(cout));
endmodule
