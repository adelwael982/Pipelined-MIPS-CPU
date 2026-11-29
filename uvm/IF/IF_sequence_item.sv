package IF_seq_item_pkg;
    import uvm_pkg::*;
    import IF_shared_pkg::*;
    `include "uvm_macros.svh"

    class IF_seq_item extends uvm_sequence_item;
        `uvm_object_utils(IF_seq_item)

        // Inputs
        rand logic        we;
        rand logic [31:0] wdata;
        rand logic [31:0] pc_in;

        // Outputs
        logic [31:0] ir;
        logic [31:0] pc_plus_4;

        // Address range: imem has 1024 entries, an index outside it reads back X.
        constraint con_addr {
            pc_in inside {[0:1023]};
        }

        // wdata is an instruction word: only the opcodes main_control decodes
        // (R-type, LW, SW, BEQ, J).
        constraint con_wdata_opcode {
            wdata[31:26] inside {6'b000000, 6'b100011, 6'b101011, 6'b000100, 6'b000010};
        }

        // R-type instructions: only the funct codes execute decodes (ADD, SUB, AND, OR).
        constraint con_wdata_func {
            (wdata[31:26] == 6'b000000) -> wdata[5:0] inside {6'b100000, 6'b100010, 6'b100100, 6'b100101};
        }

        function new(string name = "IF_seq_item");
            super.new(name);
        endfunction

        function string convert2string();
            return $sformatf("%s we=%0b wdata=%0h pc_in=%0h | ir=%0h pc_plus_4=%0h",
                             super.convert2string(), we, wdata, pc_in, ir, pc_plus_4);
        endfunction

        function string convert2string_stimulus();
            return $sformatf("we=%0b wdata=%0h pc_in=%0h", we, wdata, pc_in);
        endfunction
    endclass
endpackage