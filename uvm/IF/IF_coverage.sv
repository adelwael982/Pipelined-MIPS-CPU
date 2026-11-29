package IF_coverage_pkg;
    import uvm_pkg::*;
    import IF_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class IF_coverage extends uvm_component;
        `uvm_component_utils(IF_coverage)

        uvm_analysis_export #(IF_seq_item) cov_export;
        uvm_tlm_analysis_fifo #(IF_seq_item) cov_fifo;
        IF_seq_item cov_txn;

        // Sample monitored transactions, not intended stimulus.
        covergroup IF_cvg;
            WE: coverpoint cov_txn.we {
                bins read_only = {1'b0};
                bins write_en  = {1'b1};
            }

            PC_IN: coverpoint cov_txn.pc_in {
                bins addr_range[8] = {[0:1023]};
                ignore_bins upper_bits = {[1024:$]};
            }

            PC_PLUS_4: coverpoint cov_txn.pc_plus_4 {
                bins next_addr_range[8] = {[4:1027]};
                ignore_bins out_of_range = {[0:3], [1028:$]};
            }

            OPCODE: coverpoint cov_txn.ir[31:26] {
                bins R_TYPE   = {6'b000000};
                bins LW       = {6'b100011};
                bins SW       = {6'b101011};
                bins BEQ      = {6'b000100};
                bins J        = {6'b000010};
                bins other_op = default;
            }

            FUNCT: coverpoint cov_txn.ir[5:0] iff (cov_txn.ir[31:26] == 6'b000000) {
                bins ADD         = {6'b100000};
                bins SUB         = {6'b100010};
                bins AND         = {6'b100100};
                bins OR          = {6'b100101};
                bins other_funct = default;
            }

            WE_X_PC     : cross WE, PC_IN;
            WE_X_OPCODE : cross WE, OPCODE;
        endgroup

        function new(string name = "IF_coverage", uvm_component parent = null);
            super.new(name, parent);
            IF_cvg = new();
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
                // TODO: sample covergroup here.
                IF_cvg.sample();
            end
        endtask
    endclass
endpackage
