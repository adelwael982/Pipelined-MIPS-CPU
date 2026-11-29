package EX_sequences_pkg;
    import uvm_pkg::*;
    import EX_seq_item_pkg::*;
    `include "uvm_macros.svh"

    // Reset sequence: assert rst_n=0 for 3 cycles then de-assert
    class EX_reset_seq extends uvm_sequence #(EX_seq_item);
        `uvm_object_utils(EX_reset_seq)
        EX_seq_item item;

        function new(string name = "EX_reset_seq");
            super.new(name);
        endfunction

        task body();
            repeat (3) begin
                item = EX_seq_item::type_id::create("item");
                start_item(item);
                assert (item.randomize() with {
                    item.branch    == 0;
                    item.jump      == 0;
                    item.mem_read  == 0;
                    item.mem_write == 0;
                })
                else $error("Reset Seq: randomize failed");
                item.rst_n = 0;
                finish_item(item);
            end
            // One cycle with rst_n=1 to release reset
            item = EX_seq_item::type_id::create("item");
            start_item(item);
            assert (item.randomize() with {
                item.branch    == 0;
                item.jump      == 0;
                item.mem_read  == 0;
                item.mem_write == 0;
            })
            else $error("Reset Seq: randomize failed");
            item.rst_n = 1;
            finish_item(item);
        endtask
    endclass

    // Directed sequence: exercises all ALU ops, forwarding paths, branch/jump
    class EX_directed_seq extends uvm_sequence #(EX_seq_item);
        `uvm_object_utils(EX_directed_seq)
        EX_seq_item item;

        function new(string name = "EX_directed_seq");
            super.new(name);
        endfunction

        task body();
            // Directed corner cases: ensure aluout == 0 for ADD, SUB, AND, OR
            logic [5:0] alu_funcs[4] = '{6'b100000, 6'b100010, 6'b100100, 6'b100101};
            foreach (alu_funcs[i]) begin
                item = EX_seq_item::type_id::create("item");
                start_item(item);
                assert (item.randomize() with {
                    item.alu_op         == 2'b10;
                    item.func           == alu_funcs[i];
                    item.mem_read       == 0;
                    item.mem_write      == 0;
                    item.regwrite_exmem == 0;
                    item.regwrite_memwb == 0;
                    item.a_in           == 32'h0;
                    item.b_in           == 32'h0;
                })
                else $error("Directed Seq: Failed to randomize zero corner case");
                item.rst_n = 1;
                finish_item(item);
            end

            repeat (200000) begin
                item = EX_seq_item::type_id::create("item");
                start_item(item);
                assert (item.randomize())
                else   $error("Directed Seq: Failed to randomize");
                item.rst_n = 1;
                finish_item(item);
            end
        endtask
    endclass

    // Random sequence: ALU inputs only -- branch/jump/mem disabled to stay safe
    class EX_random_seq extends uvm_sequence #(EX_seq_item);
        `uvm_object_utils(EX_random_seq)
        EX_seq_item item;

        function new(string name = "EX_random_seq");
            super.new(name);
        endfunction

        task body();
            repeat (50000) begin
                item = EX_seq_item::type_id::create("item");
                // Unlock funct to get full ALU opcode diversity
                item.con_funct.constraint_mode(0);
                start_item(item);
                assert (item.randomize() with {
                    item.branch    == 0;
                    item.jump      == 0;
                    item.mem_read  == 0;
                    item.mem_write == 0;
                })
                else   $error("Random Seq: Failed to randomize");
                item.rst_n = 1;
                finish_item(item);
            end
        endtask
    endclass

endpackage
