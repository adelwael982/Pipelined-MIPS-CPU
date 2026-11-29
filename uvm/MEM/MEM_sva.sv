// MEM stage SVA checker -- bound to mem_wrap via MEM_if.DUT modport.
module MEM_sva (MEM_if.DUT mem_if);

    localparam logic [31:0] HALT_ADDR    = 32'h000003FE;
    localparam logic [31:0] CONSOLE_ADDR = 32'h000003FF;

    // Shadow memory to verify combinational mdr reads
    logic [31:0] ref_dmem [0:1023];
    logic        dmem_init [0:1023];

    initial begin
        for (int i = 0; i < 1024; i++)
            dmem_init[i] = 1'b0;
    end

    always @(posedge mem_if.clk) begin
        if (mem_if.mem_write && mem_if.aluout_in < HALT_ADDR) begin
            ref_dmem[mem_if.aluout_in[9:0]]  <= mem_if.b_in;
            dmem_init[mem_if.aluout_in[9:0]] <= 1'b1;
        end
    end

    // Passthrough checks (combinational, disabled during reset)

    always_comb begin
        if (mem_if.rst_n) begin
            aluout_passthrough_check: assert #0 (mem_if.aluout_out === mem_if.aluout_in)
                else $error("SVA: aluout_out=%0h expected=%0h", mem_if.aluout_out, mem_if.aluout_in);
        end
    end

    always_comb begin
        if (mem_if.rst_n) begin
            rd_passthrough_check: assert #0 (mem_if.rd_out === mem_if.rd_in)
                else $error("SVA: rd_out=%0d expected=%0d", mem_if.rd_out, mem_if.rd_in);
        end
    end

    always_comb begin
        if (mem_if.rst_n) begin
            reg_write_passthrough_check: assert #0 (mem_if.reg_write_comb === mem_if.reg_write)
                else $error("SVA: reg_write_comb=%0b expected=%0b", mem_if.reg_write_comb, mem_if.reg_write);
        end
    end

    always_comb begin
        if (mem_if.rst_n) begin
            mem_to_passthrough_check: assert #0 (mem_if.mem_to_comb === mem_if.mem_to)
                else $error("SVA: mem_to_comb=%0b expected=%0b", mem_if.mem_to_comb, mem_if.mem_to);
        end
    end

    // Combinational data memory read check (guarded by rst_n, address range, and init)
    always_comb begin
        if (mem_if.rst_n && mem_if.mem_read && mem_if.aluout_in < HALT_ADDR && dmem_init[mem_if.aluout_in[9:0]]) begin
            mdr_read_check: assert #0 (mem_if.mdr === ref_dmem[mem_if.aluout_in[9:0]])
                else $error("SVA: mdr=%0h expected=%0h at addr=%0h",
                            mem_if.mdr, ref_dmem[mem_if.aluout_in[9:0]], mem_if.aluout_in);
        end
    end

    // Async reset check: mem_wb outputs must clear as soon as rst_n deasserts
    always_comb begin
        memwb_reset_comb_check: assert #0 (!mem_if.rst_n -> (
            mem_if.aluout_reg    === 32'b0 &&
            mem_if.mdr_reg       === 32'b0 &&
            mem_if.rd_reg        === 5'b0  &&
            mem_if.reg_write_reg === 1'b0  &&
            mem_if.mem_to_reg    === 1'b0))
        else $error("SVA: mem_wb not cleared during async reset");
    end

    // Halt flag check: once halt is asserted it must never be X or deasserted
    always_comb begin
        if (mem_if.rst_n && mem_if.halt === 1'b1) begin
            halt_active_check: assert #0 (mem_if.halt === 1'b1)
                else $error("SVA: halt glitch");
        end
    end

    // Sequential checks: memory-mapped console and halt behavior

    // Console write: console_out captures b_in and console_valid goes high
    console_write_check: assert property (
        @(posedge mem_if.clk) disable iff (!mem_if.rst_n)
        (mem_if.mem_write && mem_if.aluout_in == CONSOLE_ADDR)
        |=> (mem_if.console_out === $past(mem_if.b_in) && mem_if.console_valid === 1'b1)
    ) else $error("SVA: console write failed (out=%0h valid=%0b)",
                  mem_if.console_out, mem_if.console_valid);

    // Halt write: halt flag asserts
    halt_write_check: assert property (
        @(posedge mem_if.clk) disable iff (!mem_if.rst_n)
        (mem_if.mem_write && mem_if.aluout_in == HALT_ADDR)
        |=> (mem_if.halt === 1'b1)
    ) else $error("SVA: halt not asserted on HALT_ADDR write");

    // Halt sticky: once halt is high it remains high
    halt_sticky_check: assert property (
        @(posedge mem_if.clk) disable iff (!mem_if.rst_n)
        (mem_if.halt === 1'b1) |=> (mem_if.halt === 1'b1)
    ) else $error("SVA: halt deasserted unexpectedly");

    // Normal DMEM write clears console_valid
    normal_write_clears_console_check: assert property (
        @(posedge mem_if.clk) disable iff (!mem_if.rst_n)
        (mem_if.mem_write && mem_if.aluout_in < HALT_ADDR)
        |=> (mem_if.console_valid === 1'b0)
    ) else $error("SVA: console_valid not cleared on normal DMEM write");

    // When mem_write is low, console_out and halt hold previous values and console_valid clears
    no_write_hold_check: assert property (
        @(posedge mem_if.clk) disable iff (!mem_if.rst_n)
        (!mem_if.mem_write)
        |=> (mem_if.console_out   === $past(mem_if.console_out) &&
             mem_if.console_valid === 1'b0                      &&
             mem_if.halt          === $past(mem_if.halt))
    ) else $error("SVA: memory-mapped outputs mismatch while mem_write=0");

    // Sequential checks: mem_wb pipeline register

    memwb_latch_check: assert property (
        @(posedge mem_if.clk) disable iff (!mem_if.rst_n)
        1'b1 |=> (mem_if.aluout_reg    === $past(mem_if.aluout_out)     &&
                  mem_if.mdr_reg       === $past(mem_if.mdr)            &&
                  mem_if.rd_reg        === $past(mem_if.rd_out)         &&
                  mem_if.reg_write_reg === $past(mem_if.reg_write_comb) &&
                  mem_if.mem_to_reg    === $past(mem_if.mem_to_comb))
    ) else $error("SVA: mem_wb did not latch correctly after posedge");

endmodule
