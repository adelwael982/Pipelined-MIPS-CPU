package ID_scoreboard_pkg;
    import uvm_pkg::*;
    import ID_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class ID_scoreboard extends uvm_scoreboard;
        `uvm_component_utils(ID_scoreboard)

        uvm_analysis_export #(ID_seq_item) sb_export;
        uvm_tlm_analysis_fifo #(ID_seq_item) sb_fifo;
        ID_seq_item seq_item;
        int error_count = 0;
        int correct_count = 0;

        function new(string name = "ID_scoreboard", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            sb_export = new("sb_export", this);
            sb_fifo   = new("sb_fifo", this);
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            sb_export.connect(sb_fifo.analysis_export);
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            forever begin
                sb_fifo.get(seq_item);
                // TODO: update independent reference model and compare outputs.
            end
        endtask

        function void report_phase(uvm_phase phase);
            super.report_phase(phase);
            `uvm_info("report_phase",
                $sformatf("ID correct_count=%0d error_count=%0d",
                          correct_count, error_count), UVM_LOW)
        endfunction
    endclass
endpackage
