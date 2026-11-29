// ID stage SVA checker — bound to id_wrap via ID_if.DUT modport.
module ID_sva (ID_if.DUT id_if);

    // Combinational assertions (always_comb / assert #0, disabled during reset)

    // sign_ex must always equal the sign-extension of offset (ir[15:0])
    always_comb begin
        if (id_if.rst_n) begin
            sign_ex_check: assert #0 (id_if.sign_ex === {{16{id_if.ir[15]}}, id_if.ir[15:0]})
                else $error("SVA: sign_ex=%0h expected=%0h (ir=%0h)",
                            id_if.sign_ex, {{16{id_if.ir[15]}}, id_if.ir[15:0]}, id_if.ir);
        end
    end

    // rs/rt addresses must always match ir fields
    always_comb begin
        if (id_if.rst_n) begin
            rs_field_check: assert #0 (id_if.rs_out === id_if.ir[25:21])
                else $error("SVA: rs_out=%0d expected ir[25:21]=%0d", id_if.rs_out, id_if.ir[25:21]);
        end
    end

    always_comb begin
        if (id_if.rst_n) begin
            rt_field_check: assert #0 (id_if.rt_out === id_if.ir[20:16])
                else $error("SVA: rt_out=%0d expected ir[20:16]=%0d", id_if.rt_out, id_if.ir[20:16]);
        end
    end

    // rd_out: R-type -> ir[15:11], else ir[20:16]
    always_comb begin
        if (id_if.rst_n) begin
            if (id_if.ir[31:26] == 6'b000000)
                rd_field_check_r: assert #0 (id_if.rd_out === id_if.ir[15:11])
                    else $error("SVA: rd_out=%0d expected ir[15:11]=%0d (R-type)", id_if.rd_out, id_if.ir[15:11]);
            else
                rd_field_check_i: assert #0 (id_if.rd_out === id_if.ir[20:16])
                    else $error("SVA: rd_out=%0d expected ir[20:16]=%0d (I-type)", id_if.rd_out, id_if.ir[20:16]);
        end
    end

    // func field must always match ir[5:0]
    always_comb begin
        if (id_if.rst_n) begin
            func_check: assert #0 (id_if.func === id_if.ir[5:0])
                else $error("SVA: func=%0h expected ir[5:0]=%0h", id_if.func, id_if.ir[5:0]);
        end
    end

    // branch target: aluout1 = pc + sign_ex
    always_comb begin
        if (id_if.rst_n) begin
            branch_target_check: assert #0 (id_if.aluout1 === (id_if.pc + id_if.sign_ex))
                else $error("SVA: aluout1=%0h expected pc+sign_ex=%0h", id_if.aluout1, id_if.pc + id_if.sign_ex);
        end
    end

    // Control signal combinational checks (main_control truth table)

    // R-type: reg_wire=1, mem_read=0, mem_write=0, alu_op=2'b10, branch=0, jump=0
    always_comb begin
        if (id_if.rst_n && id_if.ir[31:26] == 6'b000000)
            rtype_ctrl_check: assert #0 (id_if.reg_wire_comb === 1'b1 &&
                       id_if.mem_read_comb  === 1'b0 &&
                       id_if.mem_write_comb === 1'b0 &&
                       id_if.branch_comb    === 1'b0 &&
                       id_if.jump_comb      === 1'b0 &&
                       id_if.alu_op_comb    === 2'b10)
                else $error("SVA: R-type control mismatch ir=%0h", id_if.ir);
    end

    // LW: reg_wire=1, mem_read=1, mem_write=0, mem_to=1, alu_src=1, alu_op=2'b00, branch=0, jump=0
    always_comb begin
        if (id_if.rst_n && id_if.ir[31:26] == 6'b100011)
            lw_ctrl_check: assert #0 (id_if.reg_wire_comb  === 1'b1 &&
                       id_if.mem_read_comb  === 1'b1 &&
                       id_if.mem_write_comb === 1'b0 &&
                       id_if.mem_to_comb    === 1'b1 &&
                       id_if.alu_src_comb   === 1'b1 &&
                       id_if.branch_comb    === 1'b0 &&
                       id_if.jump_comb      === 1'b0 &&
                       id_if.alu_op_comb    === 2'b00)
                else $error("SVA: LW control mismatch ir=%0h", id_if.ir);
    end

    // SW: reg_wire=0, mem_read=0, mem_write=1, alu_src=1, alu_op=2'b00, branch=0, jump=0
    always_comb begin
        if (id_if.rst_n && id_if.ir[31:26] == 6'b101011)
            sw_ctrl_check: assert #0 (id_if.reg_wire_comb  === 1'b0 &&
                       id_if.mem_read_comb  === 1'b0 &&
                       id_if.mem_write_comb === 1'b1 &&
                       id_if.alu_src_comb   === 1'b1 &&
                       id_if.branch_comb    === 1'b0 &&
                       id_if.jump_comb      === 1'b0 &&
                       id_if.alu_op_comb    === 2'b00)
                else $error("SVA: SW control mismatch ir=%0h", id_if.ir);
    end

    // BEQ: reg_wire=0, mem_read=0, mem_write=0, branch=1, jump=0
    always_comb begin
        if (id_if.rst_n && id_if.ir[31:26] == 6'b000100)
            beq_ctrl_check: assert #0 (id_if.reg_wire_comb  === 1'b0 &&
                       id_if.mem_read_comb  === 1'b0 &&
                       id_if.mem_write_comb === 1'b0 &&
                       id_if.branch_comb    === 1'b1 &&
                       id_if.jump_comb      === 1'b0)
                else $error("SVA: BEQ control mismatch ir=%0h", id_if.ir);
    end

    // J: reg_wire=0, mem_read=0, mem_write=0, branch=0, jump=1
    always_comb begin
        if (id_if.rst_n && id_if.ir[31:26] == 6'b000010)
            j_ctrl_check: assert #0 (id_if.reg_wire_comb  === 1'b0 &&
                       id_if.mem_read_comb  === 1'b0 &&
                       id_if.mem_write_comb === 1'b0 &&
                       id_if.branch_comb    === 1'b0 &&
                       id_if.jump_comb      === 1'b1)
                else $error("SVA: J control mismatch ir=%0h", id_if.ir);
    end

    // Sequential assertion: ID_EX_reg captures correct values after posedge
    // (not stall/flush, rst deasserted)
    idex_latch_check: assert property (
        @(posedge id_if.clk) disable iff (!id_if.rst_n)
        (!id_if.stall && !id_if.branch_taken)
        |=> (id_if.a_reg         === $past(id_if.a_out)         &&
             id_if.b_reg         === $past(id_if.b_out)         &&
             id_if.sign_ex_reg   === $past(id_if.sign_ex)       &&
             id_if.aluout1_reg   === $past(id_if.aluout1)       &&
             id_if.pc_reg        === $past(id_if.pc)            &&
             id_if.rd_reg        === $past(id_if.rd_out)        &&
             id_if.rs_reg        === $past(id_if.rs_out)        &&
             id_if.rt_reg        === $past(id_if.rt_out)        &&
             id_if.func_reg      === $past(id_if.func)          &&
             id_if.reg_write_reg === $past(id_if.reg_wire_comb) &&
             id_if.mem_read_reg  === $past(id_if.mem_read_comb) &&
             id_if.mem_write_reg === $past(id_if.mem_write_comb)&&
             id_if.branch_reg    === $past(id_if.branch_comb)   &&
             id_if.jump_reg      === $past(id_if.jump_comb)     &&
             id_if.alu_op_reg    === $past(id_if.alu_op_comb)))
        else $error("SVA: ID_EX_reg did not latch correctly after posedge");

    // After reset or flush, all control outputs of ID_EX_reg must be 0
    idex_reset_check: assert property (
        @(posedge id_if.clk)
        (!id_if.rst_n || id_if.stall || id_if.branch_taken)
        |=> (id_if.reg_write_reg === 1'b0 &&
             id_if.mem_read_reg  === 1'b0 &&
             id_if.mem_write_reg === 1'b0 &&
             id_if.mem_to_reg    === 1'b0 &&
             id_if.alu_src_reg   === 1'b0 &&
             id_if.alu_op_reg    === 2'b00))
        else $error("SVA: ID_EX_reg control signals not cleared after reset/flush");

endmodule
