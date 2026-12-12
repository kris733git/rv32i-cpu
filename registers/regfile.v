// Register file: 32 x 32-bit, x0 hard-wired to zero.
// Write-before-read bypass removes the WB->ID hazard (3 instructions apart).
module regfile #(parameter BYPASS = 1) (   // BYPASS=1: pipeline (write-before-read). BYPASS=0: single-cycle (avoids a combinational loop)

    input         clk,
    input         we,
    input  [4:0]  waddr,
    input  [31:0] wdata,
    input  [4:0]  raddr1,
    input  [4:0]  raddr2,
    output [31:0] rdata1,
    output [31:0] rdata2,
    input  [4:0]  dbg_addr,
    output [31:0] dbg_data
);
    reg [31:0] regs [0:31];
    integer i;
    initial for (i = 0; i < 32; i = i + 1) regs[i] = 32'd0;

    always @(posedge clk)
        if (we && waddr != 5'd0) regs[waddr] <= wdata;

    assign rdata1 = (raddr1 == 5'd0) ? 32'd0 :
                    (BYPASS && we && waddr == raddr1) ? wdata : regs[raddr1];
    assign rdata2 = (raddr2 == 5'd0) ? 32'd0 :
                    (BYPASS && we && waddr == raddr2) ? wdata : regs[raddr2];
    assign dbg_data = regs[dbg_addr];
endmodule