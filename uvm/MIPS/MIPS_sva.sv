// Full-CPU integration SVA checker -- bound to mips_wrap via MIPS_if.DUT modport.
module MIPS_sva (MIPS_if.DUT mips_if);

    // Async reset check: PC clears immediately when rst_n=0
    always_comb begin
        pc_reset_comb_check: assert #0 (!mips_if.rst_n -> (mips_if.pc === 32'b0))
            else $error("SVA: PC=%0h not cleared during reset", mips_if.pc);
    end

    // PC must stay word-aligned during normal execution
    always_comb begin
        if (mips_if.rst_n) begin
            pc_align_check: assert #0 (mips_if.pc[1:0] === 2'b00)
                else $error("SVA: PC=%0h is not word-aligned", mips_if.pc);
        end
    end

    // Halt flag is sticky once asserted (disabled during reset)
    halt_sticky_check: assert property (
        @(posedge mips_if.clk) disable iff (!mips_if.rst_n)
        (mips_if.halt === 1'b1) |=> (mips_if.halt === 1'b1)
    ) else $error("SVA: halt deasserted unexpectedly");

    // PC holds its value on load-use stall when not overridden by branch_taken
    pc_stall_hold_check: assert property (
        @(posedge mips_if.clk) disable iff (!mips_if.rst_n)
        (mips_if.stall && !mips_if.branch_taken) |=> (mips_if.pc === $past(mips_if.pc))
    ) else $error("SVA: PC changed during stall (prev=%0h curr=%0h)", $past(mips_if.pc), mips_if.pc);

endmodule
