// Write-Back stage verification interface.
// Only DUT modport is defined; TB accesses signals via virtual WB_if.
interface WB_if(input logic clk);

    // Reset
    logic        rst_n;

    // Inputs to mem_wb
    logic [4:0]  rd_in;
    logic        reg_write;
    logic        mem_to;
    logic [31:0] aluout_in;
    logic [31:0] mdr_in;

    // Registered outputs from mem_wb (fed into write_back)
    logic [4:0]  rd_reg;
    logic        reg_write_reg;
    logic        mem_to_reg;
    logic [31:0] aluout_reg;
    logic [31:0] mdr_reg;

    // Outputs from write_back
    logic        wen;
    logic [31:0] writeback;
    logic [4:0]  rd_addr;

    // Inputs and output of hazard_detection
    logic        mem_read_idex;
    logic [4:0]  rd_idex;
    logic [4:0]  rs_ifid;
    logic [4:0]  rt_ifid;
    logic        stall;

    modport DUT (
        input  clk, rst_n,
               rd_in, reg_write, mem_to, aluout_in, mdr_in,
               mem_read_idex, rd_idex, rs_ifid, rt_ifid,
        output rd_reg, reg_write_reg, mem_to_reg, aluout_reg, mdr_reg,
               wen, writeback, rd_addr, stall
    );

endinterface
