// WB stage SVA checker -- bound to wb_wrap via WB_if.DUT modport.
module WB_sva (WB_if.DUT wb_if);

    // Write-back combinational checks (disabled during reset)

    always_comb begin
        if (wb_if.rst_n) begin
            wen_check: assert #0 (wb_if.wen === wb_if.reg_write_reg)
                else $error("SVA: wen=%0b expected=%0b", wb_if.wen, wb_if.reg_write_reg);
        end
    end

    always_comb begin
        if (wb_if.rst_n) begin
            writeback_mux_check: assert #0 (wb_if.writeback === (wb_if.mem_to_reg ? wb_if.mdr_reg : wb_if.aluout_reg))
                else $error("SVA: writeback=%0h expected=%0h (mem_to=%0b)",
                            wb_if.writeback, wb_if.mem_to_reg ? wb_if.mdr_reg : wb_if.aluout_reg, wb_if.mem_to_reg);
        end
    end

    always_comb begin
        if (wb_if.rst_n) begin
            rd_addr_check: assert #0 (wb_if.rd_addr === wb_if.rd_reg)
                else $error("SVA: rd_addr=%0d expected=%0d", wb_if.rd_addr, wb_if.rd_reg);
        end
    end

    // Hazard detection combinational check (disabled during reset)

    always_comb begin
        if (wb_if.rst_n) begin
            stall_check: assert #0 (
                wb_if.stall === (wb_if.mem_read_idex &&
                                 ((wb_if.rd_idex == wb_if.rs_ifid) || (wb_if.rd_idex == wb_if.rt_ifid)) &&
                                 (wb_if.rd_idex != 5'd0)))
                else $error("SVA: stall=%0b mismatch (mem_rd=%0b rd=%0d rs=%0d rt=%0d)",
                            wb_if.stall, wb_if.mem_read_idex, wb_if.rd_idex, wb_if.rs_ifid, wb_if.rt_ifid);
        end
    end

    // Async reset check: mem_wb outputs must clear immediately when rst_n=0

    always_comb begin
        memwb_reset_comb_check: assert #0 (!wb_if.rst_n -> (
            wb_if.rd_reg        === 5'b0  &&
            wb_if.reg_write_reg === 1'b0  &&
            wb_if.mem_to_reg    === 1'b0  &&
            wb_if.aluout_reg    === 32'b0 &&
            wb_if.mdr_reg       === 32'b0))
        else $error("SVA: mem_wb not cleared during async reset");
    end

    // Sequential check: mem_wb latches inputs on every posedge when rst_n=1

    memwb_latch_check: assert property (
        @(posedge wb_if.clk) disable iff (!wb_if.rst_n)
        1'b1 |=> (wb_if.rd_reg        === $past(wb_if.rd_in)     &&
                  wb_if.reg_write_reg === $past(wb_if.reg_write) &&
                  wb_if.mem_to_reg    === $past(wb_if.mem_to)    &&
                  wb_if.aluout_reg    === $past(wb_if.aluout_in) &&
                  wb_if.mdr_reg       === $past(wb_if.mdr_in))
    ) else $error("SVA: mem_wb did not latch correctly after posedge");

endmodule
