// simd_top.v -- Part II SIMD 8-bit adder alone on the Boolean board
// A = SW15..8, B = SW7..0, BTN1 hold = cin, BTN2 toggles SIMD_MODE (LD10), BTN3 demo, BTN0 reset.
// LD7..0 SUM, LD8 c4, LD9 cout. Servo S0 strobe, S1 A[0], S2 SUM[0], S3 cout
`timescale 1ns/1ps
module simd_top (
    input  wire        clk,
    input  wire [15:0] sw,
    input  wire [3:0]  btn,
    output wire [15:0] led,
    output wire [2:0]  rgb0,
    output wire [3:0]  d0_an,
    output wire [7:0]  d0_seg,
    output wire [3:0]  d1_an,
    output wire [7:0]  d1_seg,
    output wire [3:0]  tp
);
    fpga_top #(.ONLY(2)) u (.clk(clk), .sw(sw), .btn(btn), .led(led), .rgb0(rgb0),
        .d0_an(d0_an), .d0_seg(d0_seg), .d1_an(d1_an), .d1_seg(d1_seg), .tp(tp));
endmodule
