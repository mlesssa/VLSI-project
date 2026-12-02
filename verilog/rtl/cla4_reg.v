// Registered 4-bit CLA as in the brief's Fig. 1(i): input D-FFs (a, b, cin) capture on the
// rising clock edge, the combinational cla4 adds, output D-FFs (sum, cout) capture on the
// next rising edge (result appears 2 clock edges after the inputs are applied).
// 4 + 4 + 1 input flops and 4 + 1 output flops = 14 D-FFs, as in the transistor circuit.
module cla4_reg (
    input        clk,
    input  [3:0] a,
    input  [3:0] b,
    input        cin,
    output [3:0] sum,
    output       cout
);
    wire [3:0] a_q, b_q, s;
    wire       cin_q, co;
    dff #(4) ff_a   (.clk(clk), .d(a),   .q(a_q));     // input flops
    dff #(4) ff_b   (.clk(clk), .d(b),   .q(b_q));
    dff #(1) ff_cin (.clk(clk), .d(cin), .q(cin_q));
    cla4     u      (.a(a_q), .b(b_q), .cin(cin_q), .sum(s), .cout(co));
    dff #(4) ff_s   (.clk(clk), .d(s),   .q(sum));     // output flops
    dff #(1) ff_co  (.clk(clk), .d(co),  .q(cout));
endmodule
