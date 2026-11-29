// Instruction Decode verification interface.
// Wraps: main_control, decode (register file), ID_EX_reg pipeline register.
interface ID_if(input logic clk);

    // Inputs to DUT (id_wrap) -- driven by the driver
    logic        rst_n;        // active-low synchronous reset
    logic [31:0] ir;           // instruction word from IF/ID latch
    logic [31:0] pc;           // PC value from IF/ID latch (for branch target)
    logic [31:0] write_back;   // write-back data from WB stage (register file write)
    logic        wen;          // register-file write enable (from WB stage)
    logic [4:0]  waddr;        // register-file write address (from WB stage)
    logic        stall;        // hazard stall (flush/bubble from hazard unit)
    logic        branch_taken; // branch resolved (flush signal)

    // Combinational outputs from decode + main_control (sampled by monitor)
    logic [4:0]  rs_out;        // source register address
    logic [4:0]  rt_out;        // target register address
    logic [4:0]  rd_out;        // destination register address
    logic [5:0]  func;          // function code (R-type)
    logic [15:0] offset_out;    // immediate / branch offset
    logic [31:0] a_out;         // RF[rs] read data
    logic [31:0] b_out;         // RF[rt] read data
    logic [31:0] sign_ex;       // sign-extended immediate
    logic [31:0] aluout1;       // branch target = pc + sign_ex
    // control signals (combinational passthrough in decode)
    logic        branch_comb;
    logic        jump_comb;
    logic        reg_wire_comb;
    logic        mem_to_comb;
    logic        mem_read_comb;
    logic        alu_src_comb;
    logic        mem_write_comb;
    logic [1:0]  alu_op_comb;

    // Registered outputs from ID_EX_reg (sampled by monitor one cycle later)
    logic [31:0] a_reg;
    logic [31:0] b_reg;
    logic [31:0] sign_ex_reg;
    logic [31:0] aluout1_reg;
    logic [31:0] pc_reg;
    logic [4:0]  rd_reg;
    logic [4:0]  rs_reg;
    logic [4:0]  rt_reg;
    logic [5:0]  func_reg;
    logic        reg_write_reg;
    logic        mem_read_reg;
    logic        mem_write_reg;
    logic        mem_to_reg;
    logic        alu_src_reg;
    logic        branch_reg;
    logic        jump_reg;
    logic [1:0]  alu_op_reg;

    // Modport for DUT (id_wrap)
    modport DUT (
        input  clk, rst_n, ir, pc, write_back, wen, waddr, stall, branch_taken,
        output rs_out, rt_out, rd_out, func, offset_out,
               a_out, b_out, sign_ex, aluout1,
               branch_comb, jump_comb, reg_wire_comb, mem_to_comb,
               mem_read_comb, alu_src_comb, mem_write_comb, alu_op_comb,
               a_reg, b_reg, sign_ex_reg, aluout1_reg, pc_reg,
               rd_reg, rs_reg, rt_reg, func_reg,
               reg_write_reg, mem_read_reg, mem_write_reg, mem_to_reg,
               alu_src_reg, branch_reg, jump_reg, alu_op_reg
    );

endinterface
