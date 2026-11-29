import uvm_pkg::*;
`include "uvm_macros.svh"
import EX_test_pkg::*;

module EX_top();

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
    EX_if   ex_if(clk);
    ex_wrap DUT(ex_if);

    bind ex_wrap EX_sva ASS (ex_if);

    initial begin
        uvm_config_db#(virtual EX_if)::set(null, "uvm_test_top", "EX_IF", ex_if);
        run_test("EX_test");
    end

endmodule
