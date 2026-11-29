// Top-level wrapper connecting cpu_top to MIPS_if for UVM verification.
module mips_wrap (MIPS_if.DUT mips_if);

    cpu_top dut (
        .clk           (mips_if.clk),
        .rst_n         (mips_if.rst_n),
        .console_out   (mips_if.console_out),
        .console_valid (mips_if.console_valid),
        .halt          (mips_if.halt)
    );

    // Tap internal pipeline signals for monitor, coverage, and SVA
    assign mips_if.pc           = dut.pc;
    assign mips_if.ir_if        = dut.ir_if;
    assign mips_if.ir_id        = dut.ir_id;
    assign mips_if.stall        = dut.stall;
    assign mips_if.branch_taken = dut.branch_taken;
    assign mips_if.forward_a    = dut.forward_a;
    assign mips_if.forward_b    = dut.forward_b;
    assign mips_if.wen_wb       = dut.wen_wb;
    assign mips_if.writeback_wb = dut.writeback_wb;
    assign mips_if.rd_addr_wb   = dut.rd_addr_wb;

endmodule
