import uvm_pkg::*;
`include "uvm_macros.svh"
import IF_test_pkg::*;

module IF_top();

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
    IF_if   if_if(clk);
    if_wrap DUT(if_if);

    bind if_wrap IF_sva ASS (if_if);

    initial begin
        uvm_config_db#(virtual IF_if)::set(null, "uvm_test_top", "IF_IF", if_if);
        run_test("IF_test");
    end

endmodule
