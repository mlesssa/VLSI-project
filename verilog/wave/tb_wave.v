// Waveform testbench for the report/presentation (GTKWave pictures). Melissa Pereira, 2025112001.
// Short, annotated vector sets; the exhaustive self-checking tests are tb_cla4 / tb_simd8 / tb_reg.
// Each design gets an "exp" (expected value, A+B+cin) and an "ok" flag so the waveform shows the check.
`timescale 1ns/1ps
module tb_wave;
    // ---------------- cla4 (combinational)
    reg  [3:0] a4, b4; reg cin4;
    wire [3:0] s4; wire co4;
    wire [4:0] exp4 = a4 + b4 + cin4;
    wire       ok4  = ({co4, s4} === exp4);
    cla4 u_cla4 (.a(a4), .b(b4), .cin(cin4), .sum(s4), .cout(co4));

    // ---------------- simd_adder8 and baseline
    reg  [7:0] a8, b8; reg cin8, simd_mode;
    wire [7:0] s8, sb; wire cout_lo, co8, cob;
    simd_adder8   u_simd (.a(a8), .b(b8), .cin(cin8), .simd_mode(simd_mode), .sum(s8), .cout_lo(cout_lo), .cout(co8));
    cla8_baseline u_base (.a(a8), .b(b8), .cin(cin8), .sum(sb), .cout(cob));
    // expected: mode 0 -> 9-bit sum; mode 1 -> two independent nibble sums (cin only into the low nibble)
    wire [4:0] lo = a8[3:0] + b8[3:0] + cin8;
    wire [4:0] hi = a8[7:4] + b8[7:4];
    wire [8:0] exp8 = simd_mode ? {hi[4], hi[3:0], lo[3:0]} : a8 + b8 + cin8;
    wire       ok8  = simd_mode ? ({co8, s8} === exp8 && cout_lo === lo[4]) : ({co8, s8} === exp8);
    wire       ok_base = ({cob, sb} === a8 + b8 + cin8);

    // ---------------- cla4_reg (registered, 2-edge latency)
    reg clk = 0; always #5 clk = ~clk;
    reg  [3:0] ar, br; reg cinr;
    wire [3:0] sr; wire cor;
    cla4_reg u_reg (.clk(clk), .a(ar), .b(br), .cin(cinr), .sum(sr), .cout(cor));

    initial begin
        $dumpfile("tb_wave.vcd"); $dumpvars(0, tb_wave);
        // cla4: brief worst case A=1111 B=0000 Cin 0->1, class-notes case A=0000 B=1111, then mixed cases
        a4=4'hF; b4=4'h0; cin4=0; #10 cin4=1;
        #10 a4=4'h0; b4=4'hF; cin4=0; #10 cin4=1;
        #10 a4=4'h5; b4=4'hA; cin4=0; #10 a4=4'h7; b4=4'h9; cin4=0;
        #10 a4=4'h6; b4=4'h3; cin4=1; #10 a4=4'hF; b4=4'hF; cin4=1; #10;
    end
    initial begin
        // simd8: same operands in mode 0 then mode 1
        simd_mode=0; a8=8'hFF; b8=8'h00; cin8=0; #10 cin8=1;   // FF+00+1 = 100 (carry through all 8 bits)
        #10 a8=8'h3C; b8=8'h1F; cin8=0;                         // 3C+1F = 5B
        #10 a8=8'h88; b8=8'h88; cin8=0;                         // 88+88 = 110
        #10 simd_mode=1; a8=8'hFF; b8=8'h00; cin8=1;            // lo F+0+1=10 (cout_lo), hi F+0 = F
        #10 a8=8'h3C; b8=8'h1F; cin8=0;                         // lo C+F=1B, hi 3+1=4 -> 4B (not 5B)
        #10 a8=8'h88; b8=8'h88; cin8=0;                         // lo 8+8=10, hi 8+8=10 -> cout=1, sum 00
        #10;
    end
    initial begin
        // cla4_reg: inputs change between edges; result appears 2 rising edges later
        ar=4'hF; br=4'h0; cinr=0; #12 cinr=1; #10 ar=4'h0; br=4'hF; cinr=0; #10 cinr=1;
        #10 ar=4'h5; br=4'hA; cinr=0; #10 ar=4'h7; br=4'h9; cinr=1; #30 $finish;
    end
endmodule
