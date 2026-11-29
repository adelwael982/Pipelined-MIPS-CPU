import uvm_pkg::*;
`include "uvm_macros.svh"
import MIPS_config_pkg::*;
import mips_program_pkg::*;
import MIPS_test_pkg::*;

module MIPS_top();

    // Clock generation
    bit clk;
    initial begin
        clk = 0;
        forever begin
            #5;
            clk = ~clk;
        end
    end

    // Instantiations
    MIPS_if   mips_if(clk);
    mips_wrap dut(mips_if);
    bind mips_wrap MIPS_sva sva_b(mips_if);

    MIPS_prog_mem prog_mem;

    // Load program from mips_program.sv into imem/dmem and share with scoreboard
    initial begin
        prog_mem = MIPS_prog_mem::type_id::create("prog_mem");
        load_mips_program(prog_mem, $test$plusargs("FWD_TEST"), $test$plusargs("RAND_TEST"));

        for (int i = 0; i < 32; i++)
            dut.dut.dec.rf[i] = 32'b0;

        for (int i = 0; i < 1024; i++) begin
            dut.dut.fetch.imem[i] = 32'b0;
            dut.dut.mem.dmem[i]   = 32'b0;
        end

        for (int i = 0; i < 256; i++)
            dut.dut.fetch.imem[i] = prog_mem.imem[i];
        for (int i = 0; i < 64; i++)
            dut.dut.mem.dmem[i]   = prog_mem.dmem[i];

        uvm_config_db#(MIPS_prog_mem)::set(null, "*", "PROG_MEM", prog_mem);
        uvm_config_db#(virtual MIPS_if)::set(null, "uvm_test_top", "MIPS_IF", mips_if);
        run_test("MIPS_test");
    end

endmodule