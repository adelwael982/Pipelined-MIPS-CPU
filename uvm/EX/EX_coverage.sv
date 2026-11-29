package EX_coverage_pkg;
    import uvm_pkg::*;
    import EX_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class EX_coverage extends uvm_component;
        `uvm_component_utils(EX_coverage)

        uvm_analysis_export #(EX_seq_item) cov_export;
        uvm_tlm_analysis_fifo #(EX_seq_item) cov_fifo;
        EX_seq_item cov_txn;

        // Sample monitored transactions, not intended stimulus.
        covergroup EX_cvg;

            // ALU operation type
            ALU_OP: coverpoint cov_txn.alu_op {
                bins op_add   = {2'b00};  // LW/SW/BEQ uses ADD
                bins op_rtype = {2'b10};  // R-type functions
                ignore_bins unused = {2'b01, 2'b11};
            }

            // R-type function codes (only meaningful when alu_op == R-type)
            FUNCT: coverpoint cov_txn.func iff (cov_txn.alu_op == 2'b10) {
                bins ADD         = {6'b100000};
                bins SUB         = {6'b100010};
                bins AND         = {6'b100100};
                bins OR          = {6'b100101};
                bins other_funct = default;
            }

            // Forwarding path for operand A
            FORWARD_A: coverpoint cov_txn.forward_a {
                bins no_fwd  = {2'b00};  // no forwarding, use a_in
                bins ex_fwd  = {2'b01};  // forward from EX/MEM stage
                bins mem_fwd = {2'b10};  // forward from MEM/WB stage
                ignore_bins unused = {2'b11};
            }

            // Forwarding path for operand B
            FORWARD_B: coverpoint cov_txn.forward_b {
                bins no_fwd  = {2'b00};
                bins ex_fwd  = {2'b01};
                bins mem_fwd = {2'b10};
                ignore_bins unused = {2'b11};
            }

            // ALU output sign classification
            ALUOUT_TYPE: coverpoint cov_txn.aluout {
                bins zero     = {32'h0};
                bins positive = {[32'h00000001 : 32'h7FFFFFFF]};
                bins negative = {[32'h80000000 : 32'hFFFFFFFF]};
            }

            // Branch control signal
            BRANCH: coverpoint cov_txn.branch {
                bins not_branch = {1'b0};
                bins branch_on  = {1'b1};
            }

            // Jump control signal
            JUMP: coverpoint cov_txn.jump {
                bins not_jump = {1'b0};
                bins jump_on  = {1'b1};
            }

            // Resolved branch/jump output
            BRANCH_TAKEN: coverpoint cov_txn.branch_taken {
                bins not_taken = {1'b0};
                bins taken     = {1'b1};
            }

            // Memory access controls (passthrough to MEM stage)
            MEM_READ_CVG: coverpoint cov_txn.mem_read_comb {
                bins no_mem_rd = {1'b0};
                bins mem_rd    = {1'b1};
            }

            MEM_WRITE_CVG: coverpoint cov_txn.mem_write_comb {
                bins no_mem_wr = {1'b0};
                bins mem_wr    = {1'b1};
            }

            REG_WRITE_CVG: coverpoint cov_txn.reg_write_comb {
                bins no_reg_write = {1'b0};
                bins writes_reg   = {1'b1};
            }

            // Destination register (after rd passthrough)
            RD_ADDR: coverpoint cov_txn.rd_out {
                bins regs[8]      = {[0:15]};
                ignore_bins upper = {[16:31]};
            }

            // Crosses

            // Each R-type function vs ALU output classification
            FUNCT_X_ALUOUT: cross FUNCT, ALUOUT_TYPE;

            // Each R-type function with each forwarding path for A
            FUNCT_X_FORWARD_A: cross FUNCT, FORWARD_A;

            // Each R-type function with each forwarding path for B
            FUNCT_X_FORWARD_B: cross FUNCT, FORWARD_B;

            // All combinations of forwarding A and B paths
            FORWARD_A_X_FORWARD_B: cross FORWARD_A, FORWARD_B;

            // Branch resolved vs not (zero vs non-zero operands)
            BRANCH_X_TAKEN: cross BRANCH, BRANCH_TAKEN;

            // Jump vs branch_taken (jump=1 always causes taken=1)
            JUMP_X_TAKEN: cross JUMP, BRANCH_TAKEN {
                ignore_bins impossible =
                    binsof(JUMP.jump_on) && binsof(BRANCH_TAKEN.not_taken);
            }

            // ALU type vs memory read (LW: alu_op=00 mem_read=1)
            ALU_OP_X_MEM_READ: cross ALU_OP, MEM_READ_CVG;

            // ALU type vs memory write (SW: alu_op=00 mem_write=1)
            ALU_OP_X_MEM_WRITE: cross ALU_OP, MEM_WRITE_CVG;

            // ALU type vs register write
            ALU_OP_X_REG_WRITE: cross ALU_OP, REG_WRITE_CVG;

        endgroup

        function new(string name = "EX_coverage", uvm_component parent = null);
            super.new(name, parent);
            EX_cvg = new();
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            cov_export = new("cov_export", this);
            cov_fifo   = new("cov_fifo", this);
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            cov_export.connect(cov_fifo.analysis_export);
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            forever begin
                cov_fifo.get(cov_txn);
                EX_cvg.sample();
            end
        endtask
    endclass
endpackage
