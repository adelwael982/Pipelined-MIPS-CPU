package MEM_scoreboard_pkg;
    import uvm_pkg::*;
    import MEM_shared_pkg::*;
    import MEM_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class MEM_scoreboard extends uvm_scoreboard;
        `uvm_component_utils(MEM_scoreboard)

        uvm_analysis_export #(MEM_seq_item) sb_export;
        uvm_tlm_analysis_fifo #(MEM_seq_item) sb_fifo;
        MEM_seq_item seq_item;
        int error_count   = 0;
        int correct_count = 0;

        // Simple shadow memory model
        logic [31:0] ref_dmem [0:DMEM_DEPTH-1];
        logic [31:0] ref_console_out;
        logic        ref_console_valid;
        logic        ref_halt;

        function new(string name = "MEM_scoreboard", uvm_component parent = null);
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
            // Transactions arrive timed at posedge + #1 from the monitor
            forever begin
                sb_fifo.get(seq_item);

                // Update shadow state on mem_write (console_valid clears every cycle by default)
                ref_console_valid = 1'b0;
                if (seq_item.mem_write) begin
                    if (seq_item.aluout_in == CONSOLE_ADDR) begin
                        ref_console_out   = seq_item.b_in;
                        ref_console_valid = 1'b1;
                    end else if (seq_item.aluout_in == HALT_ADDR) begin
                        ref_halt = 1'b1;
                    end else begin
                        ref_dmem[seq_item.aluout_in[9:0]] = seq_item.b_in;
                        ref_console_valid = 1'b0;
                    end
                end

                // Check outputs when not in reset
                if (seq_item.rst_n) begin
                    if (seq_item.mem_write && seq_item.aluout_in == CONSOLE_ADDR) begin
                        if (seq_item.console_out !== ref_console_out || seq_item.console_valid !== 1'b1) begin
                            `uvm_error("SCOREBOARD", $sformatf("Console mismatch: out=%0h valid=%0b", seq_item.console_out, seq_item.console_valid))
                            error_count++;
                        end else begin
                            correct_count++;
                        end
                    end else if (seq_item.mem_write && seq_item.aluout_in == HALT_ADDR) begin
                        if (seq_item.halt !== 1'b1) begin
                            `uvm_error("SCOREBOARD", "Halt mismatch: expected halt=1")
                            error_count++;
                        end else begin
                            correct_count++;
                        end
                    end else if (seq_item.mem_write) begin
                        if (seq_item.console_valid !== 1'b0) begin
                            `uvm_error("SCOREBOARD", "console_valid not cleared on normal write")
                            error_count++;
                        end else begin
                            correct_count++;
                        end
                    end else if (seq_item.mem_read && seq_item.aluout_in < HALT_ADDR) begin
                        if (seq_item.mdr !== ref_dmem[seq_item.aluout_in[9:0]]) begin
                            `uvm_error("SCOREBOARD", $sformatf("MDR mismatch at %0h: got=%0h exp=%0h", seq_item.aluout_in, seq_item.mdr, ref_dmem[seq_item.aluout_in[9:0]]))
                            error_count++;
                        end else begin
                            correct_count++;
                        end
                    end else begin
                        correct_count++;
                    end
                end
            end
        endtask

        function void report_phase(uvm_phase phase);
            super.report_phase(phase);
            `uvm_info("report_phase",
                $sformatf("MEM correct_count=%0d error_count=%0d",
                           correct_count, error_count), UVM_LOW)
        endfunction
    endclass
endpackage
