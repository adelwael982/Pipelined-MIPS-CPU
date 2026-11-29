import uvm_pkg::*;
`include "uvm_macros.svh"
import WB_test_pkg::*;

module WB_top();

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
    WB_if wb_if(clk);
    wb_wrap dut(wb_if);
    bind wb_wrap WB_sva sva_b(wb_if);

    initial begin
        uvm_config_db#(virtual WB_if)::set(null, "uvm_test_top", "WB_IF", wb_if);
        run_test("WB_test");
    end

endmodule
