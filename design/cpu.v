module cpu_top (
    input clk,
    input rst_n,
    output [31:0] console_out,
    output console_valid,
    output halt
);

    // ================= Global hazard/flush signals =================
    wire stall, branch_taken;

    // ================= PC =================
    wire [31:0] pc, pc_next, ex_pc_next;
    PC_reg pc_reg (.clk(clk), .rst_n(rst_n), .stall(stall), .pc_next(pc_next), .pc(pc));

    // ================= IF =================
    wire [31:0] ir_if, pc_plus_4_if;
    i_f fetch (.pc_in(pc), .ir(ir_if), .pc_plus_4(pc_plus_4_if));

    assign pc_next = branch_taken ? ex_pc_next : pc_plus_4_if;

    // ================= IF/ID =================
    wire [31:0] ir_id, pc_id;
    IF_ID_reg if_id (
        .clk(clk), .rst_n(rst_n), .stall(stall), .branch_taken(branch_taken),
        .ir_in(ir_if), .pc_in(pc),
        .ir_out(ir_id), .pc_out(pc_id)
    );

    // ================= Main control (decoded from ir_id) =================
    wire branch, jump, reg_wire, mem_to, mem_read, mem_write;
    wire [1:0] alu_op;
    main_control ctrl (
        .ir(ir_id),
        .branch(branch), .jump(jump), .reg_wire(reg_wire), .mem_to(mem_to),
        .mem_read(mem_read), .mem_write(mem_write), .alu_op(alu_op)
    );

    // ================= Signals coming from write_back, needed BY decode =================
    wire wen_wb;
    wire [31:0] writeback_wb;
    wire [4:0] rd_addr_wb;

    // ================= Decode =================
    wire [4:0] rs_d, rt_d, rd_d;
    wire branch_d, jump_d, reg_wire_d, mem_to_d, mem_read_d, mem_write_d;
    wire [1:0] alu_op_d;
    wire [5:0] func_d;
    wire [15:0] offset_d;
    wire [31:0] a_d, b_d, sign_ex_d, aluout1_d;

    decode dec (
        .ir(ir_id), .pc(pc_id), .write_back(writeback_wb),
        .clk(clk), .wen(wen_wb),
        .branch(branch), .jump(jump), .reg_wire(reg_wire), .mem_to(mem_to),
        .mem_read(mem_read), .mem_write(mem_write), .alu_op(alu_op),
        .waddr(rd_addr_wb),
        .rs_out(rs_d), .rt_out(rt_d), .rd_out(rd_d),
        .branch_out(branch_d), .jump_out(jump_d), .reg_wire_out(reg_wire_d),
        .mem_to_out(mem_to_d), .mem_read_out(mem_read_d),
        .mem_write_out(mem_write_d), .alu_op_out(alu_op_d),
        .func(func_d), .offset_out(offset_d),
        .a_out(a_d), .b_out(b_d), .sign_ex(sign_ex_d), .aluout1(aluout1_d)
    );

    // ================= ID/EX =================
    wire [31:0] a_ex, b_ex, sign_ex_ex, aluout1_ex, pc_ex;
    wire [4:0] rs_ex, rt_ex, rd_ex;
    wire reg_write_ex, mem_read_ex, mem_write_ex, mem_to_ex, branch_ex, jump_ex;
    wire [1:0] alu_op_ex;
    wire [5:0] func_ex;

    ID_EX_reg id_ex (
        .clk(clk), .rst_n(rst_n), .stall(stall), .branch_taken(branch_taken),
        .a_in(a_d), .b_in(b_d), .sign_ex_in(sign_ex_d), .aluout1_in(aluout1_d), .pc_in(pc_id),
        .rd_in(rd_d), .rs_in(rs_d), .rt_in(rt_d),
        .reg_write(reg_wire_d), .mem_read(mem_read_d), .mem_write(mem_write_d),
        .mem_to(mem_to_d), .alu_src(1'b0), .branch(branch_d), .jump(jump_d),
        .alu_op(alu_op_d), .func_in(func_d),
        .a_out(a_ex), .b_out(b_ex), .sign_ex_out(sign_ex_ex), .aluout1_out(aluout1_ex), .pc_out(pc_ex),
        .rd_out(rd_ex), .rs_out(rs_ex), .rt_out(rt_ex),
        .reg_write_out(reg_write_ex), .mem_read_out(mem_read_ex), .mem_write_out(mem_write_ex),
        .mem_to_out(mem_to_ex), .branch_out(branch_ex), .jump_out(jump_ex),
        .alu_op_out(alu_op_ex), .func(func_ex)
    );

    // ================= Signals coming FROM ex_mem / write_back, needed BY forward_unit =================
    wire [31:0] b_em, aluout_em;
    wire [4:0] rd_em;
    wire reg_write_em, mem_read_em, mem_write_em, mem_to_em;

    // ================= Retired WB state for 2'b11 forwarding =================
    reg        wen_wb_d1;
    reg [4:0]  rd_wb_d1;
    reg [31:0] writeback_wb_d1;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wen_wb_d1       <= 1'b0;
            rd_wb_d1        <= 5'b0;
            writeback_wb_d1 <= 32'b0;
        end else begin
            wen_wb_d1       <= wen_wb;
            rd_wb_d1        <= rd_addr_wb;
            writeback_wb_d1 <= writeback_wb;
        end
    end

    // ================= Forwarding unit =================
    wire [1:0] forward_a, forward_b;
    forward_unit fwd (
        .rs_idex(rs_ex), .rt_idex(rt_ex),
        .rd_exmem(rd_em), .rd_memwb(rd_addr_wb), .rd_wb(rd_wb_d1),
        .regwrite_exmem(reg_write_em), .regwrite_memwb(wen_wb), .regwrite_wb(wen_wb_d1),
        .forward_a(forward_a), .forward_b(forward_b)
    );

    // ================= Execute =================
    wire reg_wire_ex_out, mem_to_ex_out, mem_read_ex_out, mem_write_ex_out;
    wire [4:0] rs_ex_out, rt_ex_out, rd_ex_out;
    wire [31:0] aluout_ex_out, b_ex_out;

    execute ex (
        .branch(branch_ex), .jump(jump_ex), .reg_wire(reg_write_ex), .mem_to(mem_to_ex),
        .mem_read(mem_read_ex), .mem_write(mem_write_ex),
        .alu_op(alu_op_ex), .forward_a(forward_a), .forward_b(forward_b),
        .func(func_ex),
        .a_in(a_ex), .b_in(b_ex),
        .sign_ex(sign_ex_ex), .aluout1(aluout1_ex), .pc(pc_ex),
        .aluout_exmem(aluout_em), .writeback_memwb(writeback_wb), .writeback_wb(writeback_wb_d1),
        .rs(rs_ex), .rt(rt_ex), .rd_in(rd_ex), 
        .reg_wire_out(reg_wire_ex_out), .mem_to_out(mem_to_ex_out),
        .mem_read_out(mem_read_ex_out), .mem_write_out(mem_write_ex_out),
        .rs_out(rs_ex_out), .rt_out(rt_ex_out), .rd_out(rd_ex_out),
        .aluout(aluout_ex_out), .pc_next(ex_pc_next), .b_out(b_ex_out), .branch_taken(branch_taken)
    );

    // ================= EX/MEM =================
    ex_mem exmem (
        .clk(clk), .rst_n(rst_n),
        .b_in(b_ex_out), .rd_in(rd_ex_out),
        .reg_write(reg_wire_ex_out), .mem_read(mem_read_ex_out),
        .mem_write(mem_write_ex_out), .mem_to(mem_to_ex_out),
        .aluout_in(aluout_ex_out),
        .b_out(b_em), .rd_out(rd_em),
        .reg_write_out(reg_write_em), .mem_read_out(mem_read_em),
        .mem_write_out(mem_write_em), .mem_to_out(mem_to_em),
        .aluout_out(aluout_em)
    );

    // ================= MEM =================
    wire [31:0] aluout_mem_out, mdr_mem_out;
    wire reg_wire_mem_out, mem_to_mem_out;
    wire [4:0] rd_mem_out;

    mem_cpu mem (
        .aluout_in(aluout_em), .b_in(b_em), .rd_in(rd_em),
        .reg_wire(reg_write_em), .clk(clk), .mem_to(mem_to_em),
        .mem_read(mem_read_em), .mem_write(mem_write_em),
        .aluout_out(aluout_mem_out), .mdr(mdr_mem_out),
        .reg_wire_out(reg_wire_mem_out), .mem_to_out(mem_to_mem_out),
        .rd_out(rd_mem_out), .console_out(console_out), .console_valid(console_valid), .halt(halt)

    );

    // ================= MEM/WB =================
    wire [31:0] aluout_wb, mdr_wb;
    wire [4:0] rd_wb;
    wire reg_write_wb, mem_to_wb;

    mem_wb memwb (
        .clk(clk), .rst_n(rst_n),
        .rd_in(rd_mem_out), .reg_write(reg_wire_mem_out), .mem_to(mem_to_mem_out),
        .aluout_in(aluout_mem_out), .mdr_in(mdr_mem_out),
        .rd_out(rd_wb), .reg_write_out(reg_write_wb), .mem_to_out(mem_to_wb),
        .aluout_out(aluout_wb), .mdr_out(mdr_wb)
    );

    // ================= Write back =================
    write_back wb (
        .mem_to(mem_to_wb), .reg_wire(reg_write_wb),
        .aluout(aluout_wb), .mdr(mdr_wb), .rd_in(rd_wb),
        .wen(wen_wb), .writeback(writeback_wb), .rd_addr(rd_addr_wb)
    );

    // ================= Hazard detection =================
    hazard_detection hazard (
        .mem_read_idex(mem_read_ex), .rd_idex(rd_ex),
        .rs_ifid(ir_id[25:21]), .rt_ifid(ir_id[20:16]),
        .stall(stall)
    );

endmodule