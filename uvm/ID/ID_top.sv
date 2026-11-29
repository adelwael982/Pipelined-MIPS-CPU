import uvm_pkg::*;
`include "uvm_macros.svh"
import ID_test_pkg::*;

module ID_top();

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
    ID_if   id_if(clk);
    id_wrap DUT(id_if);

    bind id_wrap ID_sva ASS (id_if);

    initial begin
        uvm_config_db#(virtual ID_if)::set(null, "uvm_test_top", "ID_IF", id_if);
        run_test("ID_test");
    end

endmodule
