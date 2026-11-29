package MIPS_sequences_pkg;
    import uvm_pkg::*;
    import MIPS_seq_item_pkg::*;
    `include "uvm_macros.svh"

    // Reset sequence: holds rst_n low for 3 cycles then releases
    class MIPS_reset_seq extends uvm_sequence #(MIPS_seq_item);
        `uvm_object_utils(MIPS_reset_seq)

        function new(string name = "MIPS_reset_seq");
            super.new(name);
        endfunction

        task body();
            MIPS_seq_item item;
            repeat (3) begin
                item = MIPS_seq_item::type_id::create("item");
                start_item(item);
                item.rst_n = 1'b0;
                finish_item(item);
            end
            item = MIPS_seq_item::type_id::create("item");
            start_item(item);
            item.rst_n = 1'b1;
            finish_item(item);
        endtask
    endclass

    // Fibonacci execution sequence: runs CPU with rst_n=1 until program completes
    class MIPS_fib_seq extends uvm_sequence #(MIPS_seq_item);
        `uvm_object_utils(MIPS_fib_seq)

        function new(string name = "MIPS_fib_seq");
            super.new(name);
        endfunction

        task body();
            MIPS_seq_item item;
            repeat (220) begin
                item = MIPS_seq_item::type_id::create("item");
                start_item(item);
                item.rst_n = 1'b1;
                finish_item(item);
            end
        endtask
    endclass
endpackage
