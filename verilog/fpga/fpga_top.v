// fpga_top.v -- Boolean board demo of the project adders (Spartan-7 XC7S50-1CSGA324C, 100 MHz)
//
// BTN2 selects the design (LD14..13 show it):
//   0 = Part I  4-bit CLA (cla4_reg)                 A = SW11..8, B = SW3..0
//   1 = Part II SIMD adder, SIMD_MODE = 0 (8-bit)    A = SW15..8, B = SW7..0
//   2 = Part II SIMD adder, SIMD_MODE = 1 (2 x 4-bit)
//   3 = Part II baseline 8-bit CLA (cla8_baseline_reg)
//
// BTN0 = reset (design 0, demo off)   BTN1 (hold) = cin   BTN3 = demo mode on/off
// Demo mode: A, B, cin come from a counter that steps every 1 us; an on-chip checker compares
// every output with A+B. RGB0 green = all correct, red = error.
//
// LED[7:0] = SUM (design 0: LED[3:0]), LED8 = carry out of low nibble (c4), LED9 = cout,
// LED10 = SIMD_MODE, LED11 = cin, LED12 = demo, LED14..13 = design, LED15 = heartbeat (1 Hz)
// 7-seg display 0 = A.B in hex, display 1 = cout c4 . SUM in hex
// Scope test points (servo header signal pins): S0 strobe, S1 A[0], S2 SUM[0], S3 cout
// Every adder has input and output flip-flops: outputs change 2 clock edges after the inputs.
`timescale 1ns/1ps
module fpga_top #(
    parameter integer STEP_DIV = 100,
    parameter integer DEB_DIV  = 1_000_000,
    parameter         SEG_ACTIVE_LOW = 1,
    parameter integer ONLY = 0               // 0 = all 4 designs, 1 = CLA4 only, 2 = SIMD only
)(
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
    // ---------------- buttons: synchronise + debounce ----------------
    reg [3:0] b_s1 = 0, b_s2 = 0, b_db = 0, b_prev = 0;
    reg [19:0] deb_cnt = 0;
    always @(posedge clk) begin
        b_s1 <= btn; b_s2 <= b_s1;
        if (deb_cnt == DEB_DIV-1) begin deb_cnt <= 0; b_db <= b_s2; end
        else deb_cnt <= deb_cnt + 1'b1;
        b_prev <= b_db;
    end
    wire rst    = b_db[0];
    wire press2 = b_db[2] & ~b_prev[2];
    wire press3 = b_db[3] & ~b_prev[3];

    reg [1:0] sel = (ONLY == 2) ? 2'd1 : 2'd0;
    reg       demo = 1'b0;
    always @(posedge clk)
        if (rst) begin sel <= (ONLY == 2) ? 2'd1 : 2'd0; demo <= 1'b0; end
        else begin
            if (press2 && ONLY == 0) sel <= sel + 1'b1;
            if (press2 && ONLY == 2) sel <= (sel == 2'd1) ? 2'd2 : 2'd1;
            if (press3) demo <= ~demo;
        end
    wire simd_mode = (sel == 2'd2);
    wire is4       = (sel == 2'd0);

    // ---------------- demo pattern generator (one step per 1 us) ----------------
    reg [6:0]  step_cnt = 0;
    reg [16:0] pat = 0;
    reg        strobe = 0;
    always @(posedge clk) begin
        if (rst) begin step_cnt <= 0; pat <= 0; strobe <= 0; end
        else if (step_cnt == STEP_DIV-1) begin step_cnt <= 0; pat <= pat + 1'b1; end
        else step_cnt <= step_cnt + 1'b1;
        strobe <= (step_cnt < STEP_DIV/2);
    end

    // ---------------- operands ----------------
    reg [15:0] sw_s1 = 0, sw_s2 = 0;
    always @(posedge clk) begin sw_s1 <= sw; sw_s2 <= sw_s1; end
    wire [7:0] a8   = demo ? pat[15:8] : sw_s2[15:8];
    wire [7:0] b8   = demo ? pat[7:0]  : sw_s2[7:0];
    wire       cin8 = demo ? pat[16]   : b_db[1];
    wire [3:0] a4   = demo ? pat[7:4]  : sw_s2[11:8];
    wire [3:0] b4   = demo ? pat[3:0]  : sw_s2[3:0];
    wire       cin4 = demo ? pat[8]    : b_db[1];

    // ---------------- designs under test ----------------
    wire [3:0] s4;  wire co4;
    cla4_reg u_cla4 (.clk(clk), .a(a4), .b(b4), .cin(cin4), .sum(s4), .cout(co4));

    wire [7:0] s8;  wire col8, co8;
    simd_adder8_reg u_simd (.clk(clk), .a(a8), .b(b8), .cin(cin8), .simd_mode(simd_mode),
                            .sum(s8), .cout_lo(col8), .cout(co8));

    wire [7:0] sb;  wire cob;
    cla8_baseline_reg u_base (.clk(clk), .a(a8), .b(b8), .cin(cin8), .sum(sb), .cout(cob));

    reg [7:0] sum; reg c4, cout;
    always @* case (sel)
        2'd0:    begin sum = {4'h0, s4}; c4 = co4;  cout = co4; end
        2'd3:    begin sum = sb;         c4 = 1'b0; cout = cob; end
        default: begin sum = s8;         c4 = col8; cout = co8; end
    endcase

    wire [7:0] a   = is4 ? {4'h0, a4} : a8;
    wire [7:0] b   = is4 ? {4'h0, b4} : b8;
    wire       cin = is4 ? cin4 : cin8;

    // ---------------- on-chip checker (same 2-edge latency) ----------------
    reg [7:0] a1 = 0, b1 = 0; reg c1 = 0; reg [1:0] s1 = 0;
    reg [7:0] e_sum = 0; reg e_c4 = 0, e_cout = 0;
    reg [1:0] valid = 0;
    reg [1:0] sel_d = 0;
    reg       err = 0;
    wire [4:0] lo = a1[3:0] + b1[3:0] + c1;
    wire [4:0] hi = a1[7:4] + b1[7:4] + ((s1 == 2'd2) ? 1'b0 : lo[4]);
    always @(posedge clk) begin
        sel_d <= sel;
        a1 <= a; b1 <= b; c1 <= cin; s1 <= sel;
        case (s1)
            2'd0:    begin e_sum <= {4'h0, lo[3:0]};     e_c4 <= lo[4]; e_cout <= lo[4]; end
            2'd3:    begin e_sum <= {hi[3:0], lo[3:0]};  e_c4 <= 1'b0;  e_cout <= hi[4]; end
            default: begin e_sum <= {hi[3:0], lo[3:0]};  e_c4 <= lo[4]; e_cout <= hi[4]; end
        endcase
        if (rst) begin valid <= 0; err <= 0; end
        else if (sel != sel_d) valid <= 0;
        else if (valid != 2'b11) valid <= valid + 1'b1;
        else if ({sum, c4, cout} != {e_sum, e_c4, e_cout}) err <= 1'b1;
    end

    // ---------------- LEDs ----------------
    reg [26:0] hb = 0; reg hb_led = 0;
    always @(posedge clk) begin
        hb <= (hb == 27'd49_999_999) ? 27'd0 : hb + 1'b1;
        if (hb == 0) hb_led <= ~hb_led;
    end
    assign led  = {hb_led, sel, demo, cin, simd_mode, cout, c4, sum};
    assign rgb0 = {1'b0, ~err & (valid == 2'b11), err};

    // ---------------- 7-segment displays ----------------
    reg [16:0] mux = 0; always @(posedge clk) mux <= mux + 1'b1;
    wire [1:0] dig = mux[16:15];
    reg  [3:0] n0, n1;
    always @* case (dig)
        2'd0:    begin n0 = b[3:0]; n1 = sum[3:0];     end
        2'd1:    begin n0 = b[7:4]; n1 = sum[7:4];     end
        2'd2:    begin n0 = a[3:0]; n1 = {3'b000, c4};   end
        default: begin n0 = a[7:4]; n1 = {3'b000, cout}; end
    endcase
    function [6:0] hex7;
        input [3:0] n;
        case (n)
            4'h0: hex7 = 7'b0111111; 4'h1: hex7 = 7'b0000110; 4'h2: hex7 = 7'b1011011;
            4'h3: hex7 = 7'b1001111; 4'h4: hex7 = 7'b1100110; 4'h5: hex7 = 7'b1101101;
            4'h6: hex7 = 7'b1111101; 4'h7: hex7 = 7'b0000111; 4'h8: hex7 = 7'b1111111;
            4'h9: hex7 = 7'b1101111; 4'hA: hex7 = 7'b1110111; 4'hB: hex7 = 7'b1111100;
            4'hC: hex7 = 7'b0111001; 4'hD: hex7 = 7'b1011110; 4'hE: hex7 = 7'b1111001;
            default: hex7 = 7'b1110001;
        endcase
    endfunction
    wire [3:0] an_on = 4'b0001 << dig;
    wire       dp_on = (dig == 2'd2);
    wire [7:0] g0 = {dp_on, hex7(n0)};
    wire [7:0] g1 = {dp_on, hex7(n1)};
    assign d0_an  = SEG_ACTIVE_LOW ? ~an_on : an_on;
    assign d1_an  = SEG_ACTIVE_LOW ? ~an_on : an_on;
    assign d0_seg = SEG_ACTIVE_LOW ? ~g0 : g0;
    assign d1_seg = SEG_ACTIVE_LOW ? ~g1 : g1;

    // ---------------- scope test points (servo headers S0..S3) ----------------
    assign tp = {cout, sum[0], a[0], strobe};
endmodule
