// Positive-edge D flip-flop, W bits wide (behavioural).
// In the circuit each bit is one TSPC D-FF (spice/part1_prelayout/cells.sub: .subckt tspc_dff d clk q):
// Q takes the value of D at the rising edge of clk and holds it for the rest of the cycle.
module dff #(parameter W = 1) (
    input              clk,
    input      [W-1:0] d,
    output reg [W-1:0] q
);
    always @(posedge clk) q <= d;
endmodule
