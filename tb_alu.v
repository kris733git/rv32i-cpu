`timescale 1ns/1ps
module tb_alu;
    reg [31:0] a, b; reg [3:0] ctl; wire [31:0] y;
    integer errors = 0;
    alu dut (.a(a), .b(b), .alu_ctrl(ctl), .y(y));

    task check(input [3:0] c, input [31:0] x, input [31:0] z, input [31:0] exp);
    begin
        ctl = c; a = x; b = z; #1;
        if (y !== exp) begin
            $display("FAIL ctl=%0d a=%h b=%h y=%h exp=%h", c, x, z, y, exp);
            errors = errors + 1;
        end else $display("PASS ctl=%0d a=%h b=%h y=%h", c, x, z, y);
    end endtask

    initial begin
        $dumpfile("tb_alu.vcd"); $dumpvars(0, tb_alu);
        check(4'd0, 32'd5, 32'd10, 32'd15);                        // ADD
        check(4'd1, 32'd15, 32'd5, 32'd10);                        // SUB
        check(4'd1, 32'd5, 32'd10, 32'hFFFFFFFB);                  // SUB negative
        check(4'd2, 32'h0000000F, 32'h0000000A, 32'h0000000A);     // AND
        check(4'd3, 32'd5, 32'd10, 32'd15);                        // OR
        check(4'd4, 32'hFF00FF00, 32'h0FF00FF0, 32'hF0F0F0F0);     // XOR
        check(4'd5, 32'hFFFFFFFF, 32'd1, 32'd1);                   // SLT signed (-1 < 1)
        check(4'd5, 32'd10, 32'd5, 32'd0);                         // SLT false
        check(4'd6, 32'd1, 32'd4, 32'd16);                         // SLL
        check(4'd7, 32'h80000000, 32'd4, 32'h08000000);            // SRL
        if (errors == 0) $display("tb_alu: ALL TESTS PASSED");
        else             $display("tb_alu: %0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule
