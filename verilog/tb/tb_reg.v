`timescale 1ns/1ps
// Registered versions: check 2-edge latency with random + worst-case vectors.
module tb_reg;
    reg clk = 0; always #5 clk = ~clk;   // 100 MHz
    reg [7:0] a8, b8; reg cin, mode;
    wire [3:0] s4; wire c4;
    wire [7:0] s8; wire c8lo, c8;
    cla4_reg        u4(.clk(clk), .a(a8[3:0]), .b(b8[3:0]), .cin(cin), .sum(s4), .cout(c4));
    simd_adder8_reg u8(.clk(clk), .a(a8), .b(b8), .cin(cin), .simd_mode(mode), .sum(s8), .cout_lo(c8lo), .cout(c8));
    // history of inputs for latency-2 check
    reg [7:0] ha [0:2]; reg [7:0] hb [0:2]; reg hc [0:2]; reg hm [0:2];
    integer n, errors = 0; reg [4:0] e4; reg [8:0] e8; reg [4:0] elo, ehi;
    initial begin
        $dumpfile("tb_reg.vcd"); $dumpvars(0, tb_reg);
        a8 = 0; b8 = 0; cin = 0; mode = 0;
        for (n = 0; n < 2000; n = n + 1) begin
            @(negedge clk);
            ha[1]=ha[0]; hb[1]=hb[0]; hc[1]=hc[0]; hm[1]=hm[0];
            if (n < 8) begin  // directed: worst-case carry
                a8 = 8'hFF; b8 = 8'h00; cin = n[0]; mode = n[1];
            end else begin
                a8 = $random; b8 = $random; cin = $random; mode = $random;
            end
            ha[0]=a8; hb[0]=b8; hc[0]=cin; hm[0]=mode;
            @(posedge clk); #1;
            if (n >= 2) begin
                // inputs applied before posedge n-1 appear at the outputs after posedge n (2 edges)
                e4 = ha[1][3:0] + hb[1][3:0] + hc[1];
                if (hm[1] == 0) e8 = ha[1] + hb[1] + hc[1];
                else begin elo = ha[1][3:0]+hb[1][3:0]+hc[1]; ehi = ha[1][7:4]+hb[1][7:4]; e8 = {ehi[4], ehi[3:0], elo[3:0]}; end
                if ({c4,s4} !== e4 || {c8, s8} !== e8) begin
                    errors = errors + 1; if (errors < 10) $display("FAIL n=%0d", n);
                end
            end
        end
        if (errors == 0) $display("tb_reg: PASS (registered CLA4 and SIMD8, latency 2 cycles)");
        else $display("tb_reg: FAIL, %0d errors", errors);
        $finish;
    end
endmodule
