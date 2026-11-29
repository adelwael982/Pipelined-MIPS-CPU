package ID_seq_item_pkg;
    import uvm_pkg::*;
    import ID_shared_pkg::*;
    `include "uvm_macros.svh"

    class ID_seq_item extends uvm_sequence_item;
        `uvm_object_utils(ID_seq_item)

        // Randomized DUT inputs (driven by driver)
        rand logic [31:0] ir;           // instruction word
        rand logic [31:0] pc;           // program counter value
        rand logic [31:0] write_back;   // WB-stage write-back data
        rand logic        wen;          // register-file write enable
        rand logic [4:0]  waddr;        // register-file write address
        rand logic        stall;        // hazard stall / flush
        rand logic        branch_taken; // branch resolved flush

        // Non-randomized control (driven by reset sequence)
        logic rst_n;

        // Observed combinational outputs (monitor populates)
        logic [4:0]  rs_out;
        logic [4:0]  rt_out;
        logic [4:0]  rd_out;
        logic [5:0]  func;
        logic [15:0] offset_out;
        logic [31:0] a_out;
        logic [31:0] b_out;
        logic [31:0] sign_ex;
        logic [31:0] aluout1;
        logic        branch_comb;
        logic        jump_comb;
        logic        reg_wire_comb;
        logic        mem_to_comb;
        logic        mem_read_comb;
        logic        alu_src_comb;
        logic        mem_write_comb;
        logic [1:0]  alu_op_comb;

        // Observed registered outputs (monitor populates one cycle after drive)
        logic [31:0] a_reg;
        logic [31:0] b_reg;
        logic [31:0] sign_ex_reg;
        logic [31:0] aluout1_reg;
        logic [31:0] pc_reg;
        logic [4:0]  rd_reg;
        logic [4:0]  rs_reg;
        logic [4:0]  rt_reg;
        logic [5:0]  func_reg;
        logic        reg_write_reg;
        logic        mem_read_reg;
        logic        mem_write_reg;
        logic        mem_to_reg;
        logic        alu_src_reg;
        logic        branch_reg;
        logic        jump_reg;
        logic [1:0]  alu_op_reg;

        // Constraints
        // Instruction opcode: only the opcodes main_control explicitly handles
        constraint con_opcode {
            ir[31:26] inside {
                6'b000000, // R-type
                6'b100011, // LW
                6'b101011, // SW
                6'b000100, // BEQ
                6'b000010  // J
            };
        }

        // R-type: funct must be one the EX stage ALU supports
        constraint con_funct {
            (ir[31:26] == 6'b000000) ->
                ir[5:0] inside {6'b100000, 6'b100010, 6'b100100, 6'b100101};
        }

        // Keep register addresses in the lower half to increase read-after-write hits
        constraint con_rs   { ir[25:21] inside {[0:15]}; }
        constraint con_rt   { ir[20:16] inside {[0:15]}; }
        constraint con_rd   { ir[15:11] inside {[0:15]}; }
        constraint con_waddr { waddr inside {[0:15]}; }

        // Drive stall and branch_taken rarely to avoid flooding with bubbles
        constraint con_stall        { stall        dist {0 := 90, 1 := 10}; }
        constraint con_branch_taken { branch_taken dist {0 := 90, 1 := 10}; }

        // Keep wen active most of the time for coverage diversity
        constraint con_wen { wen dist {1 := 70, 0 := 30}; }

        function new(string name = "ID_seq_item");
            super.new(name);
        endfunction

        function string convert2string();
            return $sformatf(
                "%s ir=%0h pc=%0h wen=%0b waddr=%0d wb=%0h stall=%0b bt=%0b | rs=%0d rt=%0d rd=%0d func=%0h alu_op=%0b",
                super.convert2string(), ir, pc, wen, waddr, write_back,
                stall, branch_taken, rs_out, rt_out, rd_out, func, alu_op_comb);
        endfunction

        function string convert2string_stimulus();
            return $sformatf("ir=%0h pc=%0h wen=%0b waddr=%0d stall=%0b bt=%0b",
                             ir, pc, wen, waddr, stall, branch_taken);
        endfunction
    endclass
endpackage
