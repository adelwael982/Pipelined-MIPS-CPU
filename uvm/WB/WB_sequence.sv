package WB_sequences_pkg;
    import uvm_pkg::*;
    import WB_seq_item_pkg::*;
    `include "uvm_macros.svh"

    // Reset sequence: holds rst_n low for 3 cycles then releases
    class WB_reset_seq extends uvm_sequence #(WB_seq_item);
        `uvm_object_utils(WB_reset_seq)

        function new(string name = "WB_reset_seq");
            super.new(name);
        endfunction

        task body();
            WB_seq_item item;
            repeat (3) begin
                item = WB_seq_item::type_id::create("item");
                start_item(item);
                item.rst_n         = 1'b0;
                item.rd_in         = 5'd0;
                item.reg_write     = 1'b0;
                item.mem_to        = 1'b0;
                item.aluout_in     = 32'd0;
                item.mdr_in        = 32'd0;
                item.mem_read_idex = 1'b0;
                item.rd_idex       = 5'd0;
                item.rs_ifid       = 5'd0;
                item.rt_ifid       = 5'd0;
                finish_item(item);
            end
            item = WB_seq_item::type_id::create("item");
            start_item(item);
            item.rst_n         = 1'b1;
            item.rd_in         = 5'd0;
            item.reg_write     = 1'b0;
            item.mem_to        = 1'b0;
            item.aluout_in     = 32'd0;
            item.mdr_in        = 32'd0;
            item.mem_read_idex = 1'b0;
            item.rd_idex       = 5'd0;
            item.rs_ifid       = 5'd0;
            item.rt_ifid       = 5'd0;
            finish_item(item);
        endtask
    endclass

    // Fully constrained-random sequence (20000 transactions)
    class WB_random_seq extends uvm_sequence #(WB_seq_item);
        `uvm_object_utils(WB_random_seq)

        function new(string name = "WB_random_seq");
            super.new(name);
        endfunction

        task body();
            WB_seq_item item;
            repeat (20000) begin
                item = WB_seq_item::type_id::create("item");
                start_item(item);
                assert(item.randomize());
                finish_item(item);
            end
        endtask
    endclass
endpackage
