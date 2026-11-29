package IF_sequences_pkg;
    import uvm_pkg::*;
    import IF_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class IF_directed_seq extends uvm_sequence #(IF_seq_item);
        `uvm_object_utils(IF_directed_seq)
        IF_seq_item item;

        function new(string name = "IF_directed_seq");
            super.new(name);
        endfunction

        task body();
        repeat(50000) begin
            item=IF_seq_item::type_id::create("item");
            start_item(item);
            assert (item.randomize()) 
            else   $error("Direct Sequence:Failed to randomize");
            finish_item(item);
        end
        endtask
    endclass

    class IF_random_seq_both extends uvm_sequence #(IF_seq_item);
        `uvm_object_utils(IF_random_seq_both)
        IF_seq_item item;

        function new(string name = "IF_random_seq_both");
            super.new(name);
        endfunction

        task body();
            repeat(10000) begin
            item=IF_seq_item::type_id::create("item");
            item.con_wdata_opcode.constraint_mode(0);   // switch off the opcode constraint
            item.con_wdata_func.constraint_mode(0);     // switch off the funct constraint
            start_item(item);
            assert (item.randomize()) 
            else   $error("Random Sequence Both:Failed to randomize");
            finish_item(item);
        end
        endtask
    endclass

    class IF_random_seq_op extends uvm_sequence #(IF_seq_item);
        `uvm_object_utils(IF_random_seq_op)
        IF_seq_item item;

        function new(string name = "IF_random_seq_op");
            super.new(name);
        endfunction

        task body();
            repeat(10000) begin
            item=IF_seq_item::type_id::create("item");
            item.con_wdata_opcode.constraint_mode(0);   // switch off the opcode constraint
            start_item(item);
            assert (item.randomize()) 
            else   $error("Random Sequence Opcode:Failed to randomize");
            finish_item(item);
        end
        endtask
    endclass

    class IF_random_seq_func extends uvm_sequence #(IF_seq_item);
        `uvm_object_utils(IF_random_seq_func)
        IF_seq_item item;

        function new(string name = "IF_random_seq_func");
            super.new(name);
        endfunction

        task body();
            repeat(10000) begin
            item=IF_seq_item::type_id::create("item");
            item.con_wdata_func.constraint_mode(0);     // switch off the funct constraint
            start_item(item);
            assert (item.randomize()) 
            else   $error("Random Sequence Function:Failed to randomize");
            finish_item(item);
        end
        endtask
    endclass
endpackage
