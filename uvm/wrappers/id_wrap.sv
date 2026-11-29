// ID stage DUT wrapper.
// Instantiates: main_control, decode, ID_EX_reg and wires them together.
// All testbench communication goes through ID_if.DUT modport.
module id_wrap (ID_if.DUT id_if);

    // Internal wires: main_control -> decode passthrough
    wire branch_w, jump_w, reg_wire_w, mem_to_w, mem_read_w,
         alu_src_w, mem_write_w;
    wire [1:0] alu_op_w;

    // main_control: purely combinational, decodes ir opcode
    main_control u_ctrl (
        .ir          (id_if.ir),
        .branch      (branch_w),
        .jump        (jump_w),
        .reg_wire    (reg_wire_w),
        .mem_to      (mem_to_w),
        .mem_read    (mem_read_w),
        .alu_src     (alu_src_w),
        .mem_write   (mem_write_w),
        .alu_op      (alu_op_w)
    );

    // decode: register file + combinational datapath outputs
    decode u_decode (
        .ir           (id_if.ir),
        .pc           (id_if.pc),
        .write_back   (id_if.write_back),
        .clk          (id_if.clk),
        .wen          (id_if.wen),
        .waddr        (id_if.waddr),
        // control inputs (from main_control)
        .branch       (branch_w),
        .jump         (jump_w),
        .reg_wire     (reg_wire_w),
        .mem_to       (mem_to_w),
        .mem_read     (mem_read_w),
        .mem_write    (mem_write_w),
        .alu_op       (alu_op_w),
        // combinational outputs -> interface
        .rs_out       (id_if.rs_out),
        .rt_out       (id_if.rt_out),
        .rd_out       (id_if.rd_out),
        .func         (id_if.func),
        .offset_out   (id_if.offset_out),
        .a_out        (id_if.a_out),
        .b_out        (id_if.b_out),
        .sign_ex      (id_if.sign_ex),
        .aluout1      (id_if.aluout1),
        // passthrough control outputs -> interface (combinational)
        .branch_out   (id_if.branch_comb),
        .jump_out     (id_if.jump_comb),
        .reg_wire_out (id_if.reg_wire_comb),
        .mem_to_out   (id_if.mem_to_comb),
        .mem_read_out (id_if.mem_read_comb),
        .mem_write_out(id_if.mem_write_comb),
        .alu_op_out   (id_if.alu_op_comb)
    );

    assign id_if.alu_src_comb = alu_src_w;

    // ID_EX_reg: pipeline register clocked at posedge
    ID_EX_reg u_id_ex (
        .clk          (id_if.clk),
        .rst_n        (id_if.rst_n),
        .stall        (id_if.stall),
        .branch_taken (id_if.branch_taken),
        // data inputs
        .a_in         (id_if.a_out),
        .b_in         (id_if.b_out),
        .sign_ex_in   (id_if.sign_ex),
        .aluout1_in   (id_if.aluout1),
        .pc_in        (id_if.pc),
        .rd_in        (id_if.rd_out),
        .rs_in        (id_if.rs_out),
        .rt_in        (id_if.rt_out),
        .func_in      (id_if.func),
        // control inputs
        .reg_write    (id_if.reg_wire_comb),
        .mem_read     (id_if.mem_read_comb),
        .mem_write    (id_if.mem_write_comb),
        .mem_to       (id_if.mem_to_comb),
        .alu_src      (id_if.alu_src_comb),
        .branch       (id_if.branch_comb),
        .jump         (id_if.jump_comb),
        .alu_op       (id_if.alu_op_comb),
        // registered outputs
        .a_out        (id_if.a_reg),
        .b_out        (id_if.b_reg),
        .sign_ex_out  (id_if.sign_ex_reg),
        .aluout1_out  (id_if.aluout1_reg),
        .pc_out       (id_if.pc_reg),
        .rd_out       (id_if.rd_reg),
        .rs_out       (id_if.rs_reg),
        .rt_out       (id_if.rt_reg),
        .func         (id_if.func_reg),
        .reg_write_out(id_if.reg_write_reg),
        .mem_read_out (id_if.mem_read_reg),
        .mem_write_out(id_if.mem_write_reg),
        .mem_to_out   (id_if.mem_to_reg),
        .alu_src_out  (id_if.alu_src_reg),
        .branch_out   (id_if.branch_reg),
        .jump_out     (id_if.jump_reg),
        .alu_op_out   (id_if.alu_op_reg)
    );

endmodule
