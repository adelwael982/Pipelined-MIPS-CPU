package ID_sequences_pkg;
    import uvm_pkg::*;
    import ID_seq_item_pkg::*;
    `include "uvm_macros.svh"

    // Reset sequence: assert rst_n=0 for 3 cycles, then de-assert
    class ID_reset_seq extends uvm_sequence #(ID_seq_item);
        `uvm_object_utils(ID_reset_seq)
        ID_seq_item item;

        function new(string name = "ID_reset_seq");
            super.new(name);
        endfunction

        task body();
            repeat (3) begin
                item = ID_seq_item::type_id::create("item");
                start_item(item);
                assert (item.randomize() with {
                    item.stall        == 0;
                    item.branch_taken == 0;
                })
                else $error("Reset Seq: randomize failed");
                item.rst_n = 0;   // override: hold in reset
                finish_item(item);
            end
            // One cycle with rst_n=1 to release reset
            item = ID_seq_item::type_id::create("item");
            start_item(item);
            assert (item.randomize() with {
                item.stall        == 0;
                item.branch_taken == 0;
            })
            else $error("Reset Seq: randomize failed");
            item.rst_n = 1;
            finish_item(item);
        endtask
    endclass

    // Directed sequence: exercises all 5 instruction types
    class ID_directed_seq extends uvm_sequence #(ID_seq_item);
        `uvm_object_utils(ID_directed_seq)
        ID_seq_item item;

        function new(string name = "ID_directed_seq");
            super.new(name);
        endfunction

        task body();
            repeat (50000) begin
                item = ID_seq_item::type_id::create("item");
                start_item(item);
                assert (item.randomize())
                else   $error("Directed Seq: Failed to randomize");
                item.rst_n = 1;
                finish_item(item);
            end
        endtask
    endclass

    // Random sequence: all constraints off for opcode/funct diversity
    class ID_random_seq extends uvm_sequence #(ID_seq_item);
        `uvm_object_utils(ID_random_seq)
        ID_seq_item item;

        function new(string name = "ID_random_seq");
            super.new(name);
        endfunction

        task body();
            repeat (10000) begin
                item = ID_seq_item::type_id::create("item");
                item.con_opcode.constraint_mode(0);  // allow any opcode
                item.con_funct.constraint_mode(0);   // allow any funct
                start_item(item);
                assert (item.randomize())
                else   $error("Random Seq: Failed to randomize");
                item.rst_n = 1;
                finish_item(item);
            end
        endtask
    endclass

endpackage
