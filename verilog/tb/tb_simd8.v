`timescale 1ns/1ps
// Exhaustive test of simd_adder8 (both modes) and cla8_baseline: 2^17 vectors each mode.
module tb_simd8;
    reg  [7:0] a, b; reg cin, mode;
    wire [7:0] sum; wire cout_lo, cout;
    wire [7:0] bsum; wire bcout;
    simd_adder8  dut (.a(a), .b(b), .cin(cin), .simd_mode(mode), .sum(sum), .cout_lo(cout_lo), .cout(cout));
    cla8_baseline base(.a(a), .b(b), .cin(cin), .sum(bsum), .cout(bcout));
    integer i, m, errors = 0;
    reg [8:0]  exp8;
    reg [4:0]  explo, exphi;
    initial begin
        $dumpfile("tb_simd8.vcd"); $dumpvars(0, tb_simd8);
        for (m = 0; m < 2; m = m + 1) begin
            mode = m[0];
            for (i = 0; i < 131072; i = i + 1) begin
                {cin, b, a} = i[16:0]; #1;
                if (mode == 0) begin
                    exp8 = a + b + cin;
                    if ({cout, sum} !== exp8 || {bcout, bsum} !== exp8) begin
                        errors = errors + 1;
                        if (errors < 10) $display("FAIL mode0 a=%h b=%h cin=%b got=%h%h exp=%h", a, b, cin, cout, sum, exp8);
                    end
                end else begin
                    explo = a[3:0] + b[3:0] + cin;
                    exphi = a[7:4] + b[7:4];       // upper nibble carry-in forced to 0
                    if ({cout_lo, sum[3:0]} !== explo || {cout, sum[7:4]} !== exphi) begin
                        errors = errors + 1;
                        if (errors < 10) $display("FAIL mode1 a=%h b=%h cin=%b", a, b, cin);
                    end
                end
            end
        end
        // directed vectors for annotated waveforms
        mode = 0; a = 8'hFF; b = 8'h00; cin = 0; #10; cin = 1; #10;   // worst-case ripple
        mode = 1; #10;                                               // same inputs, dual 4-bit
        a = 8'hA5; b = 8'h5B; cin = 1; #10; mode = 0; #10;
        if (errors == 0) $display("tb_simd8: PASS (2 modes x 131072 vectors, baseline checked in mode 0)");
        else $display("tb_simd8: FAIL, %0d errors", errors);
        $finish;
    end
endmodule
