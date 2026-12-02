`timescale 1ns/1ps
// Exhaustive test: all 2^9 = 512 input combinations of a, b, cin.
module tb_cla4;
    reg  [3:0] a, b; reg cin;
    wire [3:0] sum; wire cout;
    cla4 dut(.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));
    integer i, errors = 0;
    reg [4:0] exp;
    initial begin
        $dumpfile("tb_cla4.vcd"); $dumpvars(0, tb_cla4);
        for (i = 0; i < 512; i = i + 1) begin
            {cin, b, a} = i[8:0]; #5;
            exp = a + b + cin;
            if ({cout, sum} !== exp) begin
                errors = errors + 1;
                $display("FAIL a=%0d b=%0d cin=%0b got=%0d exp=%0d", a, b, cin, {cout,sum}, exp);
            end
        end
        // worst case from the brief: A=0000, B=1111, Cin 0->1 -> 10000
        a = 0; b = 15; cin = 0; #10; cin = 1; #10;
        if ({cout,sum} !== 5'b10000) begin errors = errors + 1; $display("FAIL worst case"); end
        if (errors == 0) $display("tb_cla4: PASS (512 vectors + worst case)");
        else $display("tb_cla4: FAIL, %0d errors", errors);
        $finish;
    end
endmodule
