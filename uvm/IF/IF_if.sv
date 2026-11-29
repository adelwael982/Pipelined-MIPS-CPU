// Instruction Fetch verification interface for if_wrap.
interface IF_if(input logic clk);
    // Inputs to DUT (if_wrap)
    logic        we;
    logic [31:0] pc_in;
    logic [31:0] wdata;

    // Outputs from DUT (if_wrap)
    logic [31:0] ir;
    logic [31:0] pc_plus_4;

    // Modport for DUT (if_wrap)
    modport DUT (
        input  clk, we, pc_in, wdata,
        output ir, pc_plus_4
    );

    // Modport for Testbench
    modport TB (
        input  clk, ir, pc_plus_4,
        output we, pc_in, wdata
    );
endinterface
