package ID_coverage_pkg;
    import uvm_pkg::*;
    import ID_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class ID_coverage extends uvm_component;
        `uvm_component_utils(ID_coverage)

        uvm_analysis_export #(ID_seq_item) cov_export;
        uvm_tlm_analysis_fifo #(ID_seq_item) cov_fifo;
        ID_seq_item cov_txn;

        // Sample monitored transactions, not intended stimulus.
        covergroup ID_cvg;

            // Instruction opcode
            OPCODE: coverpoint cov_txn.ir[31:26] {
                bins R_TYPE   = {6'b000000};
                bins LW       = {6'b100011};
                bins SW       = {6'b101011};
                bins BEQ      = {6'b000100};
                bins J        = {6'b000010};
                bins other_op = default;
            }

            // R-type funct codes (only meaningful when opcode == R-type)
            FUNCT: coverpoint cov_txn.ir[5:0] iff (cov_txn.ir[31:26] == 6'b000000) {
                bins ADD         = {6'b100000};
                bins SUB         = {6'b100010};
                bins AND         = {6'b100100};
                bins OR          = {6'b100101};
                bins other_funct = default;
            }

            // Register write enable
            WEN: coverpoint cov_txn.wen {
                bins write_en  = {1'b1};
                bins write_dis = {1'b0};
            }

            // Stall and branch_taken (pipeline hazard paths)
            STALL: coverpoint cov_txn.stall {
                bins no_stall = {1'b0};
                bins stalled  = {1'b1};
            }

            BRANCH_TAKEN: coverpoint cov_txn.branch_taken {
                bins not_taken = {1'b0};
                bins taken     = {1'b1};
            }

            // Combinational control outputs (should track opcode)
            ALU_OP: coverpoint cov_txn.alu_op_comb {
                bins op_add    = {2'b00};  // LW/SW
                bins op_rtype  = {2'b10};  // R-type
                ignore_bins unused = {2'b01, 2'b11};
            }

            REG_WIRE: coverpoint cov_txn.reg_wire_comb {
                bins writes_reg  = {1'b1};
                bins no_reg_write= {1'b0};
            }

            MEM_READ: coverpoint cov_txn.mem_read_comb {
                bins mem_rd     = {1'b1};
                bins no_mem_rd  = {1'b0};
            }

            MEM_WRITE: coverpoint cov_txn.mem_write_comb {
                bins mem_wr     = {1'b1};
                bins no_mem_wr  = {1'b0};
            }

            // Destination register index (rd_out / rt_out)
            RD_ADDR: coverpoint cov_txn.rd_out {
                bins regs[8] = {[0:15]};
                ignore_bins upper_regs = {[16:31]};
            }

            RS_ADDR: coverpoint cov_txn.rs_out {
                bins regs[8] = {[0:15]};
                ignore_bins upper_regs = {[16:31]};
            }

            // Write-back address
            WADDR: coverpoint cov_txn.waddr {
                bins regs[8] = {[0:15]};
                ignore_bins upper_regs = {[16:31]};
            }

            // Crosses
            OPCODE_X_WEN   : cross OPCODE, WEN;
            OPCODE_X_STALL : cross OPCODE, STALL;
            OPCODE_X_ALU_OP: cross OPCODE, ALU_OP {
                ignore_bins unreachable =
                    binsof(OPCODE.R_TYPE) && binsof(ALU_OP.op_add) ||
                    binsof(OPCODE.LW)     && binsof(ALU_OP.op_rtype) ||
                    binsof(OPCODE.SW)     && binsof(ALU_OP.op_rtype) ||
                    binsof(OPCODE.BEQ) ||
                    binsof(OPCODE.J);
            }

        endgroup

        function new(string name = "ID_coverage", uvm_component parent = null);
            super.new(name, parent);
            ID_cvg = new();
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
                ID_cvg.sample();
            end
        endtask
    endclass
endpackage
