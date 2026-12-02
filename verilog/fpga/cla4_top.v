// cla4_top.v -- Part I 4-bit CLA alone on the Boolean board
// A = SW11..8, B = SW3..0, BTN1 hold = c0, BTN3 demo (512 cases), BTN0 reset. BTN2 not used.
// LD3..0 SUM, LD8 c4, LD9 c4, LD11 c0, LD12 demo. Servo S0 strobe, S1 A[0], S2 SUM[0], S3 c4
`timescale 1ns/1ps
module cla4_top (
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
    fpga_top #(.ONLY(1)) u (.clk(clk), .sw(sw), .btn(btn), .led(led), .rgb0(rgb0),
        .d0_an(d0_an), .d0_seg(d0_seg), .d1_an(d1_an), .d1_seg(d1_seg), .tp(tp));
endmodule
