// Full processor integration verification interface for mips_wrap.
interface MIPS_if(input logic clk);
    // Driven input
    logic        rst_n;

    // Primary CPU outputs
    logic [31:0] console_out;
    logic        console_valid;
    logic        halt;

    // Tapped internal pipeline observability signals
    logic [31:0] pc;
    logic [31:0] ir_if;
    logic [31:0] ir_id;
    logic        stall;
    logic        branch_taken;
    logic [1:0]  forward_a;
    logic [1:0]  forward_b;
    logic        wen_wb;
    logic [31:0] writeback_wb;
    logic [4:0]  rd_addr_wb;

    // Modport for DUT (mips_wrap)
    modport DUT (
        input  clk, rst_n,
        output console_out, console_valid, halt,
               pc, ir_if, ir_id, stall, branch_taken,
               forward_a, forward_b, wen_wb, writeback_wb, rd_addr_wb
    );
endinterface
