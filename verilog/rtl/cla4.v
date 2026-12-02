// 4-bit carry look-ahead adder (combinational), two-level look-ahead.
// Mirrors the planned circuit: P/G stage -> (G,T) group terms -> carries -> sum.
//   g = a&b, t = a|b (used for carries), p = a^b (used for sum)
//   (G10,T10) = (g1 + t1&g0, t1&t0)   (G32,T32) = (g3 + t3&g2, t3&t2)
//   c1 = g0 + t0&c0
//   c2 = G10 + T10&c0
//   c3 = g2 + t2&G10 + t2&T10&c0
//   c4 = G32 + T32&G10 + T32&T10&c0
module cla4 (
    input  [3:0] a,
    input  [3:0] b,
    input        cin,
    output [3:0] sum,
    output       cout
);
    wire [3:0] g = a & b;
    wire [3:0] t = a | b;
    wire [3:0] p = a ^ b;

    wire G10 = g[1] | (t[1] & g[0]);
    wire T10 = t[1] & t[0];
    wire G32 = g[3] | (t[3] & g[2]);
    wire T32 = t[3] & t[2];

    wire c1 = g[0] | (t[0] & cin);
    wire c2 = G10  | (T10 & cin);
    wire c3 = g[2] | (t[2] & G10) | (t[2] & T10 & cin);
    wire c4 = G32  | (T32 & G10)  | (T32 & T10 & cin);

    assign sum  = p ^ {c3, c2, c1, cin};
    assign cout = c4;
endmodule
