`timescale 1ns/1ps
module tb_regfile;
    reg clk = 0, we = 0; reg [4:0] wa, ra1, ra2; reg [31:0] wd; wire [31:0] rd1, rd2, dbg;
    integer errors = 0;
    regfile dut (.clk(clk), .we(we), .waddr(wa), .wdata(wd), .raddr1(ra1), .raddr2(ra2),
        .rdata1(rd1), .rdata2(rd2), .dbg_addr(5'd0), .dbg_data(dbg));
    always #5 clk = ~clk;

    initial begin
        $dumpfile("tb_regfile.vcd"); $dumpvars(0, tb_regfile);
        // write x5, read back next cycle
        @(negedge clk); we=1; wa=5; wd=32'hDEADBEEF; ra1=0; ra2=0;
        @(negedge clk); we=0; ra1=5; #1;
        if (rd1 !== 32'hDEADBEEF) begin $display("FAIL read x5"); errors=errors+1; end
        else $display("PASS write/read x5");
        // x0 must stay zero
        @(negedge clk); we=1; wa=0; wd=32'hFFFFFFFF; ra1=0; #1;
        if (rd1 !== 32'd0) begin $display("FAIL x0 not zero"); errors=errors+1; end
        else $display("PASS x0 hard-wired zero");
        // write-before-read bypass (same cycle)
        @(negedge clk); we=1; wa=9; wd=32'h12345678; ra2=9; #1;
        if (rd2 !== 32'h12345678) begin $display("FAIL bypass"); errors=errors+1; end
        else $display("PASS write-before-read bypass");
        @(negedge clk); we=0;
        if (errors == 0) $display("tb_regfile: ALL TESTS PASSED");
        else             $display("tb_regfile: %0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule
