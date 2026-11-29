package MIPS_seq_item_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    class MIPS_seq_item extends uvm_sequence_item;
        `uvm_object_utils(MIPS_seq_item)

        // Driven stimulus
        rand logic rst_n;

        // Observed CPU outputs
        logic [31:0] console_out;
        logic        console_valid;
        logic        halt;

        // Observed pipeline signals
        logic [31:0] pc;
        logic [31:0] ir_if;
        logic [31:0] ir_id;
        logic        stall;
        logic        branch_taken;
        logic [1:0]  forward_a;
        logic [1:0]  forward_b;
        logic        wen_wb;
        logic [31:0] writeback_wb;
        logic [4:0]  rd_addr_wb;

        function new(string name = "MIPS_seq_item");
            super.new(name);
        endfunction

        function string convert2string();
            return $sformatf(
                "%s rst_n=%0b pc=%0h ir_id=%0h | console_valid=%0b console_out=%0d halt=%0b",
                super.convert2string(), rst_n, pc, ir_id, console_valid, console_out, halt);
        endfunction
    endclass
endpackage
