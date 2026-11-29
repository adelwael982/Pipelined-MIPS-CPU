// WB stage DUT wrapper.
// Instantiates: mem_wb, write_back, hazard_detection and wires them together.
// All testbench communication goes through WB_if.DUT modport.
module wb_wrap (WB_if.DUT wb_if);

    // mem_wb: MEM/WB pipeline register, latches WB inputs on posedge
    mem_wb u_memwb (
        .clk           (wb_if.clk),
        .rst_n         (wb_if.rst_n),
        .rd_in         (wb_if.rd_in),
        .reg_write     (wb_if.reg_write),
        .mem_to        (wb_if.mem_to),
        .aluout_in     (wb_if.aluout_in),
        .mdr_in        (wb_if.mdr_in),
        .rd_out        (wb_if.rd_reg),
        .reg_write_out (wb_if.reg_write_reg),
        .mem_to_out    (wb_if.mem_to_reg),
        .aluout_out    (wb_if.aluout_reg),
        .mdr_out       (wb_if.mdr_reg)
    );

    // write_back: selects writeback data and passes wen and rd_addr
    write_back u_wb (
        .mem_to     (wb_if.mem_to_reg),
        .reg_wire   (wb_if.reg_write_reg),
        .aluout     (wb_if.aluout_reg),
        .mdr        (wb_if.mdr_reg),
        .rd_in      (wb_if.rd_reg),
        .wen        (wb_if.wen),
        .writeback  (wb_if.writeback),
        .rd_addr    (wb_if.rd_addr)
    );

    // hazard_detection: load-use stall detector
    hazard_detection u_hazard (
        .mem_read_idex (wb_if.mem_read_idex),
        .rd_idex       (wb_if.rd_idex),
        .rs_ifid       (wb_if.rs_ifid),
        .rt_ifid       (wb_if.rt_ifid),
        .stall         (wb_if.stall)
    );

endmodule
