import uvm_pkg::*;
`include "uvm_macros.svh"
import MEM_test_pkg::*;

module MEM_top();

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
    MEM_if mem_if(clk);
    mem_wrap dut(mem_if);
    bind mem_wrap MEM_sva sva_b(mem_if);

    initial begin
        uvm_config_db#(virtual MEM_if)::set(null, "uvm_test_top", "MEM_IF", mem_if);
        run_test("MEM_test");
    end

endmodule
