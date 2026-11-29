// Execute-stage verification interface.
// Wraps: forward_unit, execute, ex_mem pipeline register.
interface EX_if(input logic clk);

    // Inputs to DUT (ex_wrap) -- driven by the driver
    logic        rst_n;              // active-low async reset
    logic [31:0] a_in;              // operand A from ID/EX reg
    logic [31:0] b_in;              // operand B from ID/EX reg
    logic [31:0] sign_ex;           // sign-extended immediate from ID/EX reg
    logic [31:0] aluout1;           // branch target address from ID/EX reg
    logic [31:0] pc;                // program counter from ID/EX reg
    logic [4:0]  rd_in;             // destination register from ID/EX reg
    logic [4:0]  rs;                // source register rs from ID/EX reg
    logic [4:0]  rt;                // source register rt from ID/EX reg
    logic [5:0]  func;              // R-type function code from ID/EX reg
    logic [1:0]  alu_op;            // ALU operation code from ID/EX reg
    logic        branch;            // branch control signal from ID/EX reg
    logic        jump;              // jump control signal from ID/EX reg
    logic        reg_write;         // register write enable from ID/EX reg
    logic        mem_to;            // memory-to-register select from ID/EX reg
    logic        mem_read;          // memory read enable from ID/EX reg
    logic        mem_write;         // memory write enable from ID/EX reg
    // Forwarding feedback signals (from EX/MEM and MEM/WB stages)
    logic [31:0] aluout_exmem;      // ALU result forwarded from EX/MEM stage
    logic [31:0] writeback_memwb;   // write-back data forwarded from MEM/WB stage
    logic [4:0]  rd_exmem;          // destination register in EX/MEM stage
    logic [4:0]  rd_memwb;          // destination register in MEM/WB stage
    logic        regwrite_exmem;    // register write enable in EX/MEM stage
    logic        regwrite_memwb;    // register write enable in MEM/WB stage

    // Combinational outputs from execute + forward_unit (sampled by monitor)
    logic [31:0] aluout;            // ALU computation result
    logic        branch_taken;      // resolved branch or jump signal
    logic [31:0] pc_next;           // next program counter value
    logic [31:0] b_out;             // raw B passthrough for MEM-stage write data
    logic [4:0]  rd_out;            // destination register passthrough
    logic [4:0]  rs_out;            // rs passthrough
    logic [4:0]  rt_out;            // rt passthrough
    logic        reg_write_comb;    // reg_write passthrough
    logic        mem_to_comb;       // mem_to passthrough
    logic        mem_read_comb;     // mem_read passthrough
    logic        mem_write_comb;    // mem_write passthrough
    logic [1:0]  forward_a;         // forwarding select for operand A
    logic [1:0]  forward_b;         // forwarding select for operand B

    // Registered outputs from EX_MEM_reg (sampled by monitor one cycle later)
    logic [31:0] aluout_reg;        // latched ALU result
    logic [31:0] b_reg;             // latched B value (MEM write data)
    logic [4:0]  rd_reg;            // latched destination register
    logic        reg_write_reg;     // latched register write enable
    logic        mem_read_reg;      // latched memory read enable
    logic        mem_write_reg;     // latched memory write enable
    logic        mem_to_reg;        // latched memory-to-register select

    // Modport for DUT (ex_wrap)
    modport DUT (
        input  clk, rst_n, a_in, b_in, sign_ex, aluout1, pc,
               rd_in, rs, rt, func, alu_op,
               branch, jump, reg_write, mem_to, mem_read, mem_write,
               aluout_exmem, writeback_memwb, rd_exmem, rd_memwb,
               regwrite_exmem, regwrite_memwb,
        output aluout, branch_taken, pc_next, b_out,
               rd_out, rs_out, rt_out,
               reg_write_comb, mem_to_comb, mem_read_comb, mem_write_comb,
               forward_a, forward_b,
               aluout_reg, b_reg, rd_reg,
               reg_write_reg, mem_read_reg, mem_write_reg, mem_to_reg
    );

endinterface
