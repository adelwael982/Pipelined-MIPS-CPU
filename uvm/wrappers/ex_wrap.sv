// EX stage DUT wrapper.
// Instantiates: forward_unit, execute, ex_mem and wires them together.
// All testbench communication goes through EX_if.DUT modport.
module ex_wrap (EX_if.DUT ex_if);

    // Internal wires: forward_unit outputs -> execute inputs
    wire [1:0] fwd_a_w, fwd_b_w;

    // forward_unit: purely combinational, computes forwarding selects
    forward_unit u_fwd (
        .rs_idex        (ex_if.rs),
        .rt_idex        (ex_if.rt),
        .rd_exmem       (ex_if.rd_exmem),
        .rd_memwb       (ex_if.rd_memwb),
        .rd_wb          (5'd0),
        .regwrite_exmem (ex_if.regwrite_exmem),
        .regwrite_memwb (ex_if.regwrite_memwb),
        .regwrite_wb    (1'b0),
        .forward_a      (fwd_a_w),
        .forward_b      (fwd_b_w)
    );

    // Drive observable forwarding selects onto the interface
    assign ex_if.forward_a = fwd_a_w;
    assign ex_if.forward_b = fwd_b_w;

    // execute: ALU + combinational control logic
    execute u_exe (
        .branch          (ex_if.branch),
        .jump            (ex_if.jump),
        .reg_wire        (ex_if.reg_write),
        .mem_to          (ex_if.mem_to),
        .mem_read        (ex_if.mem_read),
        .mem_write       (ex_if.mem_write),
        .alu_op          (ex_if.alu_op),
        .forward_a       (fwd_a_w),
        .forward_b       (fwd_b_w),
        .func            (ex_if.func),
        .a_in            (ex_if.a_in),
        .b_in            (ex_if.b_in),
        .sign_ex         (ex_if.sign_ex),
        .aluout1         (ex_if.aluout1),
        .pc              (ex_if.pc),
        .aluout_exmem    (ex_if.aluout_exmem),
        .writeback_memwb (ex_if.writeback_memwb),
        .writeback_wb    (32'd0),
        .rs              (ex_if.rs),
        .rt              (ex_if.rt),
        .rd_in           (ex_if.rd_in),
        .reg_wire_out    (ex_if.reg_write_comb),
        .mem_to_out      (ex_if.mem_to_comb),
        .mem_read_out    (ex_if.mem_read_comb),
        .mem_write_out   (ex_if.mem_write_comb),
        .branch_taken    (ex_if.branch_taken),
        .rs_out          (ex_if.rs_out),
        .rt_out          (ex_if.rt_out),
        .rd_out          (ex_if.rd_out),
        .aluout          (ex_if.aluout),
        .pc_next         (ex_if.pc_next),
        .b_out           (ex_if.b_out)
    );

    // ex_mem: EX/MEM pipeline register, latches execute outputs on posedge
    ex_mem u_exmem (
        .clk            (ex_if.clk),
        .rst_n          (ex_if.rst_n),
        .b_in           (ex_if.b_out),          // raw B passthrough from execute
        .rd_in          (ex_if.rd_out),          // destination register from execute
        .reg_write      (ex_if.reg_write_comb),  // register write enable
        .mem_read       (ex_if.mem_read_comb),   // memory read enable
        .mem_write      (ex_if.mem_write_comb),  // memory write enable
        .mem_to         (ex_if.mem_to_comb),     // memory-to-register select
        .aluout_in      (ex_if.aluout),          // ALU result from execute
        .b_out          (ex_if.b_reg),
        .rd_out         (ex_if.rd_reg),
        .reg_write_out  (ex_if.reg_write_reg),
        .mem_read_out   (ex_if.mem_read_reg),
        .mem_write_out  (ex_if.mem_write_reg),
        .mem_to_out     (ex_if.mem_to_reg),
        .aluout_out     (ex_if.aluout_reg)
    );

endmodule
