// Memory stage verification interface.
// Only DUT modport is defined; TB accesses signals via virtual MEM_if.
interface MEM_if(input logic clk);

    // Reset
    logic        rst_n;

    // Inputs to mem_cpu (from EX/MEM pipeline register)
    logic [31:0] aluout_in;
    logic [31:0] b_in;
    logic [4:0]  rd_in;
    logic        reg_write;
    logic        mem_to;
    logic        mem_read;
    logic        mem_write;

    // Combinational and memory-mapped outputs from mem_cpu
    logic [31:0] aluout_out;
    logic [31:0] mdr;
    logic [4:0]  rd_out;
    logic        reg_write_comb;
    logic        mem_to_comb;
    logic [31:0] console_out;
    logic        console_valid;
    logic        halt;

    // Registered outputs from mem_wb
    logic [31:0] aluout_reg;
    logic [31:0] mdr_reg;
    logic [4:0]  rd_reg;
    logic        reg_write_reg;
    logic        mem_to_reg;

    modport DUT (
        input  clk, rst_n,
               aluout_in, b_in, rd_in,
               reg_write, mem_to, mem_read, mem_write,
        output aluout_out, mdr, rd_out,
               reg_write_comb, mem_to_comb,
               console_out, console_valid, halt,
               aluout_reg, mdr_reg, rd_reg,
               reg_write_reg, mem_to_reg
    );

endinterface
