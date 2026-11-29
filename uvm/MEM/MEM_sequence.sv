package MEM_sequences_pkg;
    import uvm_pkg::*;
    import MEM_shared_pkg::*;
    import MEM_seq_item_pkg::*;
    `include "uvm_macros.svh"

    // Reset sequence: holds rst_n low for 3 cycles then releases
    class MEM_reset_seq extends uvm_sequence #(MEM_seq_item);
        `uvm_object_utils(MEM_reset_seq)

        function new(string name = "MEM_reset_seq");
            super.new(name);
        endfunction

        task body();
            MEM_seq_item item;
            repeat (3) begin
                item = MEM_seq_item::type_id::create("item");
                start_item(item);
                item.rst_n     = 1'b0;
                item.aluout_in = 32'd0;
                item.b_in      = 32'd0;
                item.rd_in     = 5'd0;
                item.reg_write = 1'b0;
                item.mem_to    = 1'b0;
                item.mem_read  = 1'b0;
                item.mem_write = 1'b0;
                finish_item(item);
            end
            item = MEM_seq_item::type_id::create("item");
            start_item(item);
            item.rst_n     = 1'b1;
            item.aluout_in = 32'd0;
            item.b_in      = 32'd0;
            item.rd_in     = 5'd0;
            item.reg_write = 1'b0;
            item.mem_to    = 1'b0;
            item.mem_read  = 1'b0;
            item.mem_write = 1'b0;
            finish_item(item);
        endtask
    endclass

    // Directed init sequence: pre-writes dmem[0:15] so random reads never see X
    class MEM_init_seq extends uvm_sequence #(MEM_seq_item);
        `uvm_object_utils(MEM_init_seq)

        function new(string name = "MEM_init_seq");
            super.new(name);
        endfunction

        task body();
            MEM_seq_item item;
            for (int i = 0; i < 16; i++) begin
                item = MEM_seq_item::type_id::create("item");
                start_item(item);
                item.rst_n     = 1'b1;
                item.aluout_in = i;
                item.rd_in     = i[4:0];
                item.reg_write = 1'b0;
                item.mem_to    = 1'b0;
                item.mem_read  = 1'b0;
                item.mem_write = 1'b1;
                if (i == 0)     item.b_in = 32'h00000000;
                else if (i < 8) item.b_in = 32'h00000010 + i;
                else            item.b_in = 32'h80000000 | i;
                finish_item(item);
            end
        endtask
    endclass

    // Constrained-random sequence with large loop count
    class MEM_random_seq extends uvm_sequence #(MEM_seq_item);
        `uvm_object_utils(MEM_random_seq)

        function new(string name = "MEM_random_seq");
            super.new(name);
        endfunction

        task body();
            MEM_seq_item item;
            repeat (10000) begin
                item = MEM_seq_item::type_id::create("item");
                start_item(item);
                assert(item.randomize());
                finish_item(item);
            end
        endtask
    endclass
endpackage
