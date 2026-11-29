// MEM stage DUT wrapper.
// Instantiates: mem_cpu, mem_wb and wires them together.
// All testbench communication goes through MEM_if.DUT modport.
module mem_wrap (MEM_if.DUT mem_if);

    // mem_cpu: data memory + memory-mapped console/halt + control passthroughs
    mem_cpu u_mem (
        .aluout_in     (mem_if.aluout_in),
        .b_in          (mem_if.b_in),
        .rd_in         (mem_if.rd_in),
        .reg_wire      (mem_if.reg_write),
        .clk           (mem_if.clk),
        .mem_to        (mem_if.mem_to),
        .mem_read      (mem_if.mem_read),
        .mem_write     (mem_if.mem_write),
        .aluout_out    (mem_if.aluout_out),
        .mdr           (mem_if.mdr),
        .console_out   (mem_if.console_out),
        .reg_wire_out  (mem_if.reg_write_comb),
        .mem_to_out    (mem_if.mem_to_comb),
        .halt          (mem_if.halt),
        .console_valid (mem_if.console_valid),
        .rd_out        (mem_if.rd_out)
    );

    // mem_wb: MEM/WB pipeline register, latches mem_cpu outputs on posedge
    mem_wb u_memwb (
        .clk           (mem_if.clk),
        .rst_n         (mem_if.rst_n),
        .rd_in         (mem_if.rd_out),
        .reg_write     (mem_if.reg_write_comb),
        .mem_to        (mem_if.mem_to_comb),
        .aluout_in     (mem_if.aluout_out),
        .mdr_in        (mem_if.mdr),
        .rd_out        (mem_if.rd_reg),
        .reg_write_out (mem_if.reg_write_reg),
        .mem_to_out    (mem_if.mem_to_reg),
        .aluout_out    (mem_if.aluout_reg),
        .mdr_out       (mem_if.mdr_reg)
    );

endmodule
