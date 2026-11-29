package MIPS_scoreboard_pkg;
    import uvm_pkg::*;
    import MIPS_seq_item_pkg::*;
    import MIPS_config_pkg::*;
    `include "uvm_macros.svh"

    class MIPS_scoreboard extends uvm_scoreboard;
        `uvm_component_utils(MIPS_scoreboard)

        uvm_analysis_export #(MIPS_seq_item) sb_export;
        uvm_tlm_analysis_fifo #(MIPS_seq_item) sb_fifo;
        MIPS_seq_item seq_item;
        MIPS_prog_mem prog_mem;

        localparam logic [31:0] CONSOLE_ADDR = 32'h000003FF;
        localparam logic [31:0] HALT_ADDR    = 32'h000003FE;

        logic [4:0]  exp_rd[$];
        logic [31:0] exp_data[$];
        logic [31:0] exp_console[$];

        logic halt_seen = 0;
        int   error_count = 0;
        int   correct_count = 0;

        function new(string name = "MIPS_scoreboard", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            sb_export = new("sb_export", this);
            sb_fifo   = new("sb_fifo", this);
            if (!uvm_config_db#(MIPS_prog_mem)::get(this, "", "PROG_MEM", prog_mem))
                `uvm_fatal("build_phase", "SCOREBOARD: Unable to get PROG_MEM")
            run_ref_model(prog_mem);
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            sb_export.connect(sb_fifo.analysis_export);
        endfunction

        // Simple architectural MIPS reference model (reusable for any program)
        function void run_ref_model(MIPS_prog_mem prog);
            logic [31:0] rf [0:31];
            logic [31:0] dmem [0:63];
            logic [31:0] pc, instr, addr, val, sign_ex;
            logic [5:0]  op, func;
            logic [4:0]  rs, rt, rd;
            int          steps;

            foreach (rf[i])   rf[i]   = 32'b0;
            foreach (dmem[i]) dmem[i] = prog.dmem[i];
            exp_rd.delete();
            exp_data.delete();
            exp_console.delete();

            pc    = 32'b0;
            steps = 0;
            while (steps < 500) begin
                steps++;
                instr   = prog.imem[pc];
                op      = instr[31:26];
                rs      = instr[25:21];
                rt      = instr[20:16];
                rd      = instr[15:11];
                func    = instr[5:0];
                sign_ex = {{16{instr[15]}}, instr[15:0]};

                if (op == 6'b000000) begin
                    if (func == 6'b100000)      val = rf[rs] + rf[rt];
                    else if (func == 6'b100010) val = rf[rs] - rf[rt];
                    else if (func == 6'b100100) val = rf[rs] & rf[rt];
                    else if (func == 6'b100101) val = rf[rs] | rf[rt];
                    else                        val = rf[rs] + rf[rt];
                    if (rd != 5'd0) begin
                        rf[rd] = val;
                        exp_rd.push_back(rd);
                        exp_data.push_back(val);
                    end
                    pc = pc + 32'd4;
                end else if (op == 6'b100011) begin
                    addr = rf[rs] + sign_ex;
                    val  = dmem[addr[5:0]];
                    if (rt != 5'd0) begin
                        rf[rt] = val;
                        exp_rd.push_back(rt);
                        exp_data.push_back(val);
                    end
                    pc = pc + 32'd4;
                end else if (op == 6'b101011) begin
                    addr = rf[rs] + sign_ex;
                    if (addr == CONSOLE_ADDR) begin
                        exp_console.push_back(rf[rt]);
                        pc = pc + 32'd4;
                    end else if (addr == HALT_ADDR) begin
                        break;
                    end else begin
                        dmem[addr[5:0]] = rf[rt];
                        pc = pc + 32'd4;
                    end
                end else if (op == 6'b000100) begin
                    if (rf[rs] == rf[rt])
                        pc = pc + sign_ex;
                    else
                        pc = pc + 32'd4;
                end else if (op == 6'b000010) begin
                    pc = {pc[31:28], instr[25:0], 2'b00};
                end else begin
                    pc = pc + 32'd4;
                end
            end
        endfunction

        // One helper for every comparison
        function void check_val(string what, logic [31:0] got, logic [31:0] exp);
            if (got !== exp) begin
                `uvm_error("SB", $sformatf("%s: got %0d, expected %0d", what, got, exp))
                error_count++;
            end else
                correct_count++;
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            forever begin
                sb_fifo.get(seq_item);

                if (!seq_item.rst_n) begin
                    halt_seen = 0;
                end else begin
                    // 1) Register write-back: compare against the model's next write
                    if (seq_item.wen_wb && seq_item.rd_addr_wb != 0) begin
                        if (exp_rd.size() == 0) begin
                            `uvm_error("SB", $sformatf("Unexpected WB: rd=%0d data=%0d",
                                                       seq_item.rd_addr_wb, seq_item.writeback_wb))
                            error_count++;
                        end else begin
                            check_val("WB reg",  seq_item.rd_addr_wb, exp_rd.pop_front());
                            check_val("WB data", seq_item.writeback_wb, exp_data.pop_front());
                        end
                    end

                    // 2) Console: compare whenever console_valid is asserted
                    if (seq_item.console_valid) begin
                        if (exp_console.size() == 0) begin
                            `uvm_error("SB", $sformatf("Unexpected console: %0d", seq_item.console_out))
                            error_count++;
                        end else begin
                            check_val("console", seq_item.console_out, exp_console.pop_front());
                        end
                    end

                    // 3) Remember that the CPU halted
                    if (seq_item.halt) halt_seen = 1;
                end
            end
        endtask

        function void report_phase(uvm_phase phase);
            super.report_phase(phase);
            if (!halt_seen || exp_rd.size() != 0 || exp_console.size() != 0) begin
                `uvm_error("SB", "Program incomplete: no halt, or expected results never appeared")
                error_count++;
            end
            `uvm_info("SB", $sformatf("correct=%0d errors=%0d", correct_count, error_count), UVM_LOW)
        endfunction
    endclass
endpackage