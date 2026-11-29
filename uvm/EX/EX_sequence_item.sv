package EX_seq_item_pkg;
    import uvm_pkg::*;
    import EX_shared_pkg::*;
    `include "uvm_macros.svh"

    class EX_seq_item extends uvm_sequence_item;
        `uvm_object_utils(EX_seq_item)

        // Randomized DUT inputs (driven by driver)
        rand logic [31:0] a_in;              // operand A from ID/EX reg
        rand logic [31:0] b_in;              // operand B from ID/EX reg
        rand logic [31:0] sign_ex;           // sign-extended immediate
        rand logic [31:0] aluout1;           // branch target address
        rand logic [31:0] pc;               // program counter
        rand logic [4:0]  rd_in;             // destination register
        rand logic [4:0]  rs;               // source register rs
        rand logic [4:0]  rt;               // source register rt
        rand logic [5:0]  func;             // R-type function code
        rand logic [1:0]  alu_op;            // ALU operation code
        rand logic        branch;            // branch control
        rand logic        jump;              // jump control
        rand logic        reg_write;         // register write enable
        rand logic        mem_to;            // memory-to-register select
        rand logic        mem_read;          // memory read enable
        rand logic        mem_write;         // memory write enable
        // Forwarding feedback inputs
        rand logic [31:0] aluout_exmem;      // ALU result from EX/MEM stage
        rand logic [31:0] writeback_memwb;   // write-back data from MEM/WB stage
        rand logic [4:0]  rd_exmem;          // destination in EX/MEM stage
        rand logic [4:0]  rd_memwb;          // destination in MEM/WB stage
        rand logic        regwrite_exmem;    // reg write enable in EX/MEM stage
        rand logic        regwrite_memwb;    // reg write enable in MEM/WB stage

        // Non-randomized control (driven by reset sequence)
        logic rst_n;

        // Observed combinational outputs (monitor populates)
        logic [31:0] aluout;
        logic        branch_taken;
        logic [31:0] pc_next;
        logic [31:0] b_out;
        logic [4:0]  rd_out;
        logic [4:0]  rs_out;
        logic [4:0]  rt_out;
        logic        reg_write_comb;
        logic        mem_to_comb;
        logic        mem_read_comb;
        logic        mem_write_comb;
        logic [1:0]  forward_a;
        logic [1:0]  forward_b;

        // Observed registered outputs (monitor populates one cycle later)
        logic [31:0] aluout_reg;
        logic [31:0] b_reg;
        logic [4:0]  rd_reg;
        logic        reg_write_reg;
        logic        mem_read_reg;
        logic        mem_write_reg;
        logic        mem_to_reg;

        // Constraints

        // ALU operation: only values main_control produces
        constraint con_alu_op {
            alu_op inside {2'b00, 2'b10};
        }

        // R-type funct: only the four ALU-supported codes
        constraint con_funct {
            (alu_op == 2'b10) ->
                func inside {6'b100000, 6'b100010, 6'b100100, 6'b100101};
        }

        // Keep register indices in lower half for more forwarding hits
        constraint con_rd_in   { rd_in   inside {[0:15]}; }
        constraint con_rs      { rs      inside {[0:15]}; }
        constraint con_rt      { rt      inside {[0:15]}; }
        constraint con_rd_exmem { rd_exmem inside {[0:15]}; }
        constraint con_rd_memwb  { rd_memwb  inside {[0:15]}; }

        // Branch and jump are mutually exclusive in MIPS
        constraint con_branch_jump { !(branch && jump); }

        // Drive branch and jump rarely to keep pipeline mostly running
        constraint con_branch { branch dist {0 := 85, 1 := 15}; }
        constraint con_jump   { jump   dist {0 := 85, 1 := 15}; }

        // Memory read and write are mutually exclusive
        constraint con_mem_excl { !(mem_read && mem_write); }

        // Keep forwarding active roughly half the time for coverage diversity
        constraint con_regwrite_exmem { regwrite_exmem dist {0 := 50, 1 := 50}; }
        constraint con_regwrite_memwb { regwrite_memwb dist {0 := 50, 1 := 50}; }

        function new(string name = "EX_seq_item");
            super.new(name);
        endfunction

        function string convert2string();
            return $sformatf(
                "%s alu_op=%0b func=%0h a=%0h b=%0h rd=%0d rs=%0d rt=%0d | aluout=%0h bt=%0b fwd_a=%0b fwd_b=%0b",
                super.convert2string(), alu_op, func, a_in, b_in,
                rd_in, rs, rt, aluout, branch_taken, forward_a, forward_b);
        endfunction

        function string convert2string_stimulus();
            return $sformatf("alu_op=%0b func=%0h a=%0h b=%0h branch=%0b jump=%0b mem_rd=%0b mem_wr=%0b",
                             alu_op, func, a_in, b_in, branch, jump, mem_read, mem_write);
        endfunction
    endclass
endpackage
