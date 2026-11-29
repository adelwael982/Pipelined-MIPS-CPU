package WB_coverage_pkg;
    import uvm_pkg::*;
    import WB_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class WB_coverage extends uvm_component;
        `uvm_component_utils(WB_coverage)

        uvm_analysis_export #(WB_seq_item) cov_export;
        uvm_tlm_analysis_fifo #(WB_seq_item) cov_fifo;
        WB_seq_item cov_txn;

        // Sample monitored transactions after posedge + #1.
        covergroup WB_cvg;

            // mem_to_reg mux select
            MEM_TO_CVG: coverpoint cov_txn.mem_to_reg {
                bins sel_alu = {1'b0};
                bins sel_mdr = {1'b1};
            }

            // Register write enable
            REG_WRITE_CVG: coverpoint cov_txn.reg_write_reg {
                bins no_wr = {1'b0};
                bins wr    = {1'b1};
            }

            // Output writeback value classification
            WRITEBACK_TYPE: coverpoint cov_txn.writeback {
                bins zero     = {32'h0};
                bins positive = {[32'h00000001 : 32'h7FFFFFFF]};
                bins negative = {[32'h80000000 : 32'hFFFFFFFF]};
            }

            // Destination register address
            RD_ADDR_CVG: coverpoint cov_txn.rd_addr {
                bins regs[8]      = {[0:15]};
                ignore_bins upper = {[16:31]};
            }

            // Hazard detection: mem_read_idex
            MEM_READ_IDEX_CVG: coverpoint cov_txn.mem_read_idex {
                bins no_mem_rd = {1'b0};
                bins mem_rd    = {1'b1};
            }

            // Hazard detection: whether rd_idex is x0 (zero register)
            RD_IDEX_ZERO_CVG: coverpoint (cov_txn.rd_idex == 5'd0) {
                bins nonzero = {1'b0};
                bins zero    = {1'b1};
            }

            // Hazard detection: rs match
            RS_MATCH_CVG: coverpoint (cov_txn.rd_idex == cov_txn.rs_ifid) {
                bins no_match = {1'b0};
                bins match    = {1'b1};
            }

            // Hazard detection: rt match
            RT_MATCH_CVG: coverpoint (cov_txn.rd_idex == cov_txn.rt_ifid) {
                bins no_match = {1'b0};
                bins match    = {1'b1};
            }

            // Hazard detection stall output
            STALL_CVG: coverpoint cov_txn.stall {
                bins no_stall = {1'b0};
                bins stalled  = {1'b1};
            }

            // Crosses

            // Mux select vs writeback data classification
            MEM_TO_X_WRITEBACK: cross MEM_TO_CVG, WRITEBACK_TYPE;

            // Mux select vs register write enable
            MEM_TO_X_REG_WRITE: cross MEM_TO_CVG, REG_WRITE_CVG;

            // Full hazard detection input truth table
            HAZARD_INPUT_CROSS: cross MEM_READ_IDEX_CVG, RD_IDEX_ZERO_CVG, RS_MATCH_CVG, RT_MATCH_CVG;

            // mem_read_idex vs stall output
            MEM_READ_IDEX_X_STALL: cross MEM_READ_IDEX_CVG, STALL_CVG {
                ignore_bins impossible =
                    binsof(MEM_READ_IDEX_CVG.no_mem_rd) && binsof(STALL_CVG.stalled);
            }

        endgroup

        function new(string name = "WB_coverage", uvm_component parent = null);
            super.new(name, parent);
            WB_cvg = new();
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
                WB_cvg.sample();
            end
        endtask
    endclass
endpackage
