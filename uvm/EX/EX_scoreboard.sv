package EX_scoreboard_pkg;
    import uvm_pkg::*;
    import EX_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class EX_scoreboard extends uvm_scoreboard;
        `uvm_component_utils(EX_scoreboard)

        uvm_analysis_export #(EX_seq_item) sb_export;
        uvm_tlm_analysis_fifo #(EX_seq_item) sb_fifo;
        EX_seq_item seq_item;
        int error_count   = 0;
        int correct_count = 0;

        function new(string name = "EX_scoreboard", uvm_component parent = null);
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
            // ALU reference model variables
            logic [31:0] a_fwd_exp;
            logic [31:0] b_mux_exp;
            logic [1:0]  alu_ctrl_exp;
            logic [31:0] aluout_exp;

            super.run_phase(phase);
            // Transactions arrive timed at posedge + #1 from the monitor
            forever begin
                sb_fifo.get(seq_item);

                // Skip during reset -- outputs may be don't-care
                if (!seq_item.rst_n) continue;

                // Step 1: Resolve forwarded operand A using DUT's forward_a decision
                case (seq_item.forward_a)
                    2'b01:   a_fwd_exp = seq_item.aluout_exmem;
                    2'b10:   a_fwd_exp = seq_item.writeback_memwb;
                    default: a_fwd_exp = seq_item.a_in;
                endcase

                // Step 2: Resolve muxed operand B (mem_read/mem_write override)
                if (seq_item.mem_read_comb || seq_item.mem_write_comb)
                    b_mux_exp = seq_item.sign_ex;
                else begin
                    case (seq_item.forward_b)
                        2'b01:   b_mux_exp = seq_item.aluout_exmem;
                        2'b10:   b_mux_exp = seq_item.writeback_memwb;
                        default: b_mux_exp = seq_item.b_in;
                    endcase
                end

                // Step 3: Decode ALU control from alu_op and func
                casex (seq_item.alu_op)
                    2'b00:   alu_ctrl_exp = 2'b00; // ADD
                    2'b10: begin
                        case (seq_item.func)
                            6'b100000: alu_ctrl_exp = 2'b00; // ADD
                            6'b100010: alu_ctrl_exp = 2'b01; // SUB
                            6'b100100: alu_ctrl_exp = 2'b10; // AND
                            6'b100101: alu_ctrl_exp = 2'b11; // OR
                            default:   alu_ctrl_exp = 2'b00;
                        endcase
                    end
                    default: alu_ctrl_exp = 2'b00;
                endcase

                // Step 4: Compute expected ALU output
                case (alu_ctrl_exp)
                    2'b00:   aluout_exp = a_fwd_exp + b_mux_exp;
                    2'b01:   aluout_exp = a_fwd_exp - b_mux_exp;
                    2'b10:   aluout_exp = a_fwd_exp & b_mux_exp;
                    2'b11:   aluout_exp = a_fwd_exp | b_mux_exp;
                    default: aluout_exp = a_fwd_exp + b_mux_exp;
                endcase

                // Step 5: Compare ALU output only -- everything else is covered by SVA
                if (seq_item.aluout !== aluout_exp) begin
                    `uvm_error("SCOREBOARD",
                        $sformatf("ALU mismatch: got=%0h expected=%0h (alu_ctrl=%0b a=%0h b=%0h)",
                                  seq_item.aluout, aluout_exp, alu_ctrl_exp, a_fwd_exp, b_mux_exp))
                    error_count++;
                end else begin
                    correct_count++;
                end
            end
        endtask

        function void report_phase(uvm_phase phase);
            super.report_phase(phase);
            `uvm_info("report_phase",
                $sformatf("EX correct_count=%0d error_count=%0d",
                           correct_count, error_count), UVM_LOW)
        endfunction
    endclass
endpackage
