package MIPS_coverage_pkg;
    import uvm_pkg::*;
    import MIPS_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class MIPS_coverage extends uvm_component;
        `uvm_component_utils(MIPS_coverage)

        uvm_analysis_export #(MIPS_seq_item) cov_export;
        uvm_tlm_analysis_fifo #(MIPS_seq_item) cov_fifo;
        MIPS_seq_item cov_txn;

        covergroup MIPS_cvg;

            // Instruction opcodes decoded in ID stage
            OPCODE_CVG: coverpoint cov_txn.ir_id[31:26] iff (cov_txn.rst_n && cov_txn.ir_id != 32'h0) {
                bins r_type = {6'b000000};
                bins lw     = {6'b100011};
                bins sw     = {6'b101011};
                bins beq    = {6'b000100};
                bins j      = {6'b000010};
            }

            // R-type function codes
            FUNC_CVG: coverpoint cov_txn.ir_id[5:0] iff (cov_txn.rst_n && cov_txn.ir_id[31:26] == 6'b000000 && cov_txn.ir_id != 32'h0) {
                bins add_op = {6'b100000};
                bins sub_op = {6'b100010};
                bins and_op = {6'b100100};
                bins or_op  = {6'b100101};
            }

            // Hazard stall
            STALL_CVG: coverpoint cov_txn.stall iff (cov_txn.rst_n) {
                bins no_stall = {1'b0};
                bins stalled  = {1'b1};
            }

            // Branch/jump taken flush
            BRANCH_TAKEN_CVG: coverpoint cov_txn.branch_taken iff (cov_txn.rst_n) {
                bins not_taken = {1'b0};
                bins taken     = {1'b1};
            }

            // Forwarding A modes
            FWD_A_CVG: coverpoint cov_txn.forward_a iff (cov_txn.rst_n) {
                bins no_fwd   = {2'b00};
                bins ex_mem   = {2'b01};
                bins mem_wb   = {2'b10};
                bins wb       = {2'b11};
            }

            // Forwarding B modes
            FWD_B_CVG: coverpoint cov_txn.forward_b iff (cov_txn.rst_n) {
                bins no_fwd   = {2'b00};
                bins ex_mem   = {2'b01};
                bins mem_wb   = {2'b10};
                bins wb       = {2'b11};
            }

            // Console valid and halt outputs
            CONSOLE_VALID_CVG: coverpoint cov_txn.console_valid iff (cov_txn.rst_n) {
                bins low  = {1'b0};
                bins high = {1'b1};
            }

            HALT_CVG: coverpoint cov_txn.halt iff (cov_txn.rst_n) {
                bins running = {1'b0};
                bins halted  = {1'b1};
            }

            WEN_WB_CVG: coverpoint cov_txn.wen_wb iff (cov_txn.rst_n) {
                bins no_wr = {1'b0};
                bins wr    = {1'b1};
            }

        endgroup

        function new(string name = "MIPS_coverage", uvm_component parent = null);
            super.new(name, parent);
            MIPS_cvg = new();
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
                MIPS_cvg.sample();
            end
        endtask
    endclass
endpackage
