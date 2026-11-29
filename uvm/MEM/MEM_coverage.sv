package MEM_coverage_pkg;
    import uvm_pkg::*;
    import MEM_shared_pkg::*;
    import MEM_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class MEM_coverage extends uvm_component;
        `uvm_component_utils(MEM_coverage)

        uvm_analysis_export #(MEM_seq_item) cov_export;
        uvm_tlm_analysis_fifo #(MEM_seq_item) cov_fifo;
        MEM_seq_item cov_txn;

        // Sample monitored transactions after posedge + #1.
        covergroup MEM_cvg;

            // Target address region (normal DMEM, halt, console)
            ADDR_TYPE: coverpoint cov_txn.aluout_in {
                bins normal_dmem  = {[32'h00000000 : 32'h000003FD]};
                bins halt_addr    = {HALT_ADDR};
                bins console_addr = {CONSOLE_ADDR};
            }

            // Memory write enable
            MEM_WRITE_CVG: coverpoint cov_txn.mem_write {
                bins no_wr = {1'b0};
                bins wr    = {1'b1};
            }

            // Memory read enable
            MEM_READ_CVG: coverpoint cov_txn.mem_read {
                bins no_rd = {1'b0};
                bins rd    = {1'b1};
            }

            // Register write passthrough
            REG_WRITE_CVG: coverpoint cov_txn.reg_write_comb {
                bins no_reg_wr = {1'b0};
                bins reg_wr    = {1'b1};
            }

            // Mem-to-reg passthrough
            MEM_TO_CVG: coverpoint cov_txn.mem_to_comb {
                bins from_alu = {1'b0};
                bins from_mem = {1'b1};
            }

            // Console valid flag
            CONSOLE_VALID_CVG: coverpoint cov_txn.console_valid iff (cov_txn.console_valid !== 1'bx) {
                bins not_valid = {1'b0};
                bins valid     = {1'b1};
            }

            // Halt flag (starts X before first halt write, then transitions to 1)
            HALT_CVG: coverpoint cov_txn.halt iff (cov_txn.halt !== 1'bx) {
                bins halted = {1'b1};
            }

            // Write data sign classification
            B_IN_TYPE: coverpoint cov_txn.b_in {
                bins zero     = {32'h0};
                bins positive = {[32'h00000001 : 32'h7FFFFFFF]};
                bins negative = {[32'h80000000 : 32'hFFFFFFFF]};
            }

            // Memory read data sign classification (when reading normal DMEM)
            MDR_TYPE: coverpoint cov_txn.mdr iff (cov_txn.mem_read && cov_txn.aluout_in < HALT_ADDR) {
                bins zero     = {32'h0};
                bins positive = {[32'h00000001 : 32'h7FFFFFFF]};
                bins negative = {[32'h80000000 : 32'hFFFFFFFF]};
            }

            // Destination register passthrough
            RD_ADDR: coverpoint cov_txn.rd_out {
                bins regs[8]      = {[0:15]};
                ignore_bins upper = {[16:31]};
            }

            // Crosses

            // Address region vs memory write
            ADDR_X_MEM_WRITE: cross ADDR_TYPE, MEM_WRITE_CVG;

            // Address region vs memory read
            ADDR_X_MEM_READ: cross ADDR_TYPE, MEM_READ_CVG;

            // Memory write vs memory read (mutually exclusive)
            MEM_WRITE_X_MEM_READ: cross MEM_WRITE_CVG, MEM_READ_CVG {
                ignore_bins both_active =
                    binsof(MEM_WRITE_CVG.wr) && binsof(MEM_READ_CVG.rd);
            }

            // Memory write vs console_valid
            // console_valid is a 1-cycle pulse asserted only on CONSOLE_ADDR write
            MEM_WRITE_X_CONSOLE_VALID: cross MEM_WRITE_CVG, CONSOLE_VALID_CVG {
                ignore_bins no_wr_valid =
                    binsof(MEM_WRITE_CVG.no_wr) && binsof(CONSOLE_VALID_CVG.valid);
            }

            // Address region vs console_valid
            ADDR_X_CONSOLE_VALID: cross ADDR_TYPE, CONSOLE_VALID_CVG {
                ignore_bins non_console_valid =
                    (binsof(ADDR_TYPE.halt_addr) || binsof(ADDR_TYPE.normal_dmem)) &&
                    binsof(CONSOLE_VALID_CVG.valid);
            }

            // Control passthrough combinations
            REG_WRITE_X_MEM_TO: cross REG_WRITE_CVG, MEM_TO_CVG;

            // Memory write vs write data sign
            MEM_WRITE_X_B_IN: cross MEM_WRITE_CVG, B_IN_TYPE;

        endgroup

        function new(string name = "MEM_coverage", uvm_component parent = null);
            super.new(name, parent);
            MEM_cvg = new();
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
                MEM_cvg.sample();
            end
        endtask
    endclass
endpackage
