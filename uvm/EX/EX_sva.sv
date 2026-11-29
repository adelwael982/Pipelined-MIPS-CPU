// EX stage SVA checker -- bound to ex_wrap via EX_if.DUT modport.
module EX_sva (EX_if.DUT ex_if);

    // Reference model signals used across assertion blocks
    logic [31:0] a_fwd_ref;       // expected forwarded operand A
    logic [31:0] b_mux_ref;       // expected muxed operand B (ALU input)
    logic [1:0]  alu_ctrl_ref;    // expected ALU control from alu_op + func decode
    logic [31:0] exp_aluout_ref;  // expected ALU output
    logic        zero_ref;         // expected zero flag (a_fwd == b_mux)
    logic [25:0] target_ref;      // expected jump target address bits
    logic [1:0]  fwd_a_expected;  // expected forward_a recomputed from raw inputs
    logic [1:0]  fwd_b_expected;  // expected forward_b recomputed from raw inputs

    // Recompute forwarding selects independently to verify forward_unit output
    always_comb begin
        if (ex_if.regwrite_exmem && ex_if.rd_exmem != 5'b0 && ex_if.rd_exmem == ex_if.rs)
            fwd_a_expected = 2'b01;
        else if (ex_if.regwrite_memwb && ex_if.rd_memwb != 5'b0 && ex_if.rd_memwb == ex_if.rs)
            fwd_a_expected = 2'b10;
        else
            fwd_a_expected = 2'b00;

        if (ex_if.regwrite_exmem && ex_if.rd_exmem != 5'b0 && ex_if.rd_exmem == ex_if.rt)
            fwd_b_expected = 2'b01;
        else if (ex_if.regwrite_memwb && ex_if.rd_memwb != 5'b0 && ex_if.rd_memwb == ex_if.rt)
            fwd_b_expected = 2'b10;
        else
            fwd_b_expected = 2'b00;
    end

    // ALU reference model -- uses DUT's forwarding decision to isolate ALU check
    always_comb begin
        // Mux A: use DUT's forward_a output to select operand
        case (ex_if.forward_a)
            2'b01:   a_fwd_ref = ex_if.aluout_exmem;
            2'b10:   a_fwd_ref = ex_if.writeback_memwb;
            default: a_fwd_ref = ex_if.a_in;
        endcase

        // Mux B: mem_read/mem_write override takes priority over forwarding
        if (ex_if.mem_read || ex_if.mem_write)
            b_mux_ref = ex_if.sign_ex;
        else begin
            case (ex_if.forward_b)
                2'b01:   b_mux_ref = ex_if.aluout_exmem;
                2'b10:   b_mux_ref = ex_if.writeback_memwb;
                default: b_mux_ref = ex_if.b_in;
            endcase
        end

        // ALU control decode (mirrors execute.v casex logic)
        casex (ex_if.alu_op)
            2'b00:   alu_ctrl_ref = 2'b00; // ADD
            2'b10: begin
                case (ex_if.func)
                    6'b100000: alu_ctrl_ref = 2'b00; // ADD
                    6'b100010: alu_ctrl_ref = 2'b01; // SUB
                    6'b100100: alu_ctrl_ref = 2'b10; // AND
                    6'b100101: alu_ctrl_ref = 2'b11; // OR
                    default:   alu_ctrl_ref = 2'b00;
                endcase
            end
            default: alu_ctrl_ref = 2'b00;
        endcase

        // Expected ALU output
        case (alu_ctrl_ref)
            2'b00:   exp_aluout_ref = a_fwd_ref + b_mux_ref;
            2'b01:   exp_aluout_ref = a_fwd_ref - b_mux_ref;
            2'b10:   exp_aluout_ref = a_fwd_ref & b_mux_ref;
            2'b11:   exp_aluout_ref = a_fwd_ref | b_mux_ref;
            default: exp_aluout_ref = a_fwd_ref + b_mux_ref;
        endcase

        // Zero flag: set when both ALU operands are equal
        zero_ref = (a_fwd_ref == b_mux_ref) ? 1'b1 : 1'b0;

        // Jump target: ir[25:0] reconstructed from rs/rt/sign_ex fields
        target_ref = {ex_if.rs, ex_if.rt, ex_if.sign_ex[15:0]};
    end

    // Passthrough checks (disabled during reset)

    always_comb begin
        if (ex_if.rst_n) begin
            rd_passthrough_check: assert #0 (ex_if.rd_out === ex_if.rd_in)
                else $error("SVA: rd_out=%0d expected rd_in=%0d", ex_if.rd_out, ex_if.rd_in);
        end
    end

    always_comb begin
        if (ex_if.rst_n) begin
            rs_passthrough_check: assert #0 (ex_if.rs_out === ex_if.rs)
                else $error("SVA: rs_out=%0d expected rs=%0d", ex_if.rs_out, ex_if.rs);
        end
    end

    always_comb begin
        if (ex_if.rst_n) begin
            rt_passthrough_check: assert #0 (ex_if.rt_out === ex_if.rt)
                else $error("SVA: rt_out=%0d expected rt=%0d", ex_if.rt_out, ex_if.rt);
        end
    end

    always_comb begin
        if (ex_if.rst_n) begin
            b_passthrough_check: assert #0 (ex_if.b_out === ex_if.b_in)
                else $error("SVA: b_out=%0h expected b_in=%0h", ex_if.b_out, ex_if.b_in);
        end
    end

    always_comb begin
        if (ex_if.rst_n) begin
            reg_write_passthrough_check: assert #0 (ex_if.reg_write_comb === ex_if.reg_write)
                else $error("SVA: reg_write_comb=%0b expected=%0b", ex_if.reg_write_comb, ex_if.reg_write);
        end
    end

    always_comb begin
        if (ex_if.rst_n) begin
            mem_to_passthrough_check: assert #0 (ex_if.mem_to_comb === ex_if.mem_to)
                else $error("SVA: mem_to_comb=%0b expected=%0b", ex_if.mem_to_comb, ex_if.mem_to);
        end
    end

    always_comb begin
        if (ex_if.rst_n) begin
            mem_read_passthrough_check: assert #0 (ex_if.mem_read_comb === ex_if.mem_read)
                else $error("SVA: mem_read_comb=%0b expected=%0b", ex_if.mem_read_comb, ex_if.mem_read);
        end
    end

    always_comb begin
        if (ex_if.rst_n) begin
            mem_write_passthrough_check: assert #0 (ex_if.mem_write_comb === ex_if.mem_write)
                else $error("SVA: mem_write_comb=%0b expected=%0b", ex_if.mem_write_comb, ex_if.mem_write);
        end
    end

    // Forwarding unit correctness checks

    always_comb begin
        if (ex_if.rst_n) begin
            forward_a_check: assert #0 (ex_if.forward_a === fwd_a_expected)
                else $error("SVA: forward_a=%0b expected=%0b (rs=%0d rd_exmem=%0d rd_memwb=%0d)",
                            ex_if.forward_a, fwd_a_expected, ex_if.rs, ex_if.rd_exmem, ex_if.rd_memwb);
        end
    end

    always_comb begin
        if (ex_if.rst_n) begin
            forward_b_check: assert #0 (ex_if.forward_b === fwd_b_expected)
                else $error("SVA: forward_b=%0b expected=%0b (rt=%0d rd_exmem=%0d rd_memwb=%0d)",
                            ex_if.forward_b, fwd_b_expected, ex_if.rt, ex_if.rd_exmem, ex_if.rd_memwb);
        end
    end

    // ALU output correctness check

    always_comb begin
        if (ex_if.rst_n) begin
            aluout_check: assert #0 (ex_if.aluout === exp_aluout_ref)
                else $error("SVA: aluout=%0h expected=%0h (alu_ctrl=%0b a_fwd=%0h b_mux=%0h)",
                            ex_if.aluout, exp_aluout_ref, alu_ctrl_ref, a_fwd_ref, b_mux_ref);
        end
    end

    // Branch/jump resolved output check

    always_comb begin
        if (ex_if.rst_n) begin
            branch_taken_check: assert #0 (ex_if.branch_taken === (ex_if.jump || (ex_if.branch && zero_ref)))
                else $error("SVA: branch_taken=%0b expected=%0b (jump=%0b branch=%0b zero=%0b)",
                            ex_if.branch_taken, ex_if.jump || (ex_if.branch && zero_ref),
                            ex_if.jump, ex_if.branch, zero_ref);
        end
    end

    // Next PC computation check

    always_comb begin
        if (ex_if.rst_n) begin
            pc_next_check: assert #0 (
                ex_if.pc_next === (ex_if.jump                ? {ex_if.pc[31:28], target_ref, 2'b00} :
                                  (ex_if.branch && zero_ref) ? ex_if.aluout1                       :
                                                               ex_if.pc + 32'd4))
                else $error("SVA: pc_next=%0h (jump=%0b branch=%0b zero=%0b)",
                            ex_if.pc_next, ex_if.jump, ex_if.branch, zero_ref);
        end
    end

    // Async reset check: EX_MEM_reg must clear as soon as rst_n deasserts

    always_comb begin
        exmem_reset_comb_check: assert #0 (!ex_if.rst_n -> (
            ex_if.aluout_reg    === 32'b0 &&
            ex_if.b_reg         === 32'b0 &&
            ex_if.rd_reg        === 5'b0  &&
            ex_if.reg_write_reg === 1'b0  &&
            ex_if.mem_read_reg  === 1'b0  &&
            ex_if.mem_write_reg === 1'b0  &&
            ex_if.mem_to_reg    === 1'b0))
        else $error("SVA: EX_MEM_reg not cleared during async reset");
    end

    // Sequential check: EX_MEM_reg latches execute outputs on every posedge

    exmem_latch_check: assert property (
        @(posedge ex_if.clk) disable iff (!ex_if.rst_n)
        1'b1 |=> (ex_if.aluout_reg    === $past(ex_if.aluout)         &&
                  ex_if.b_reg         === $past(ex_if.b_out)          &&
                  ex_if.rd_reg        === $past(ex_if.rd_out)         &&
                  ex_if.reg_write_reg === $past(ex_if.reg_write_comb) &&
                  ex_if.mem_read_reg  === $past(ex_if.mem_read_comb)  &&
                  ex_if.mem_write_reg === $past(ex_if.mem_write_comb) &&
                  ex_if.mem_to_reg    === $past(ex_if.mem_to_comb))
    ) else $error("SVA: EX_MEM_reg did not latch correctly after posedge");

    // Sequential check: EX_MEM_reg outputs cleared after reset

    exmem_reset_check: assert property (
        @(posedge ex_if.clk)
        (!ex_if.rst_n)
        |=> (ex_if.aluout_reg    === 32'b0 &&
             ex_if.b_reg         === 32'b0 &&
             ex_if.rd_reg        === 5'b0  &&
             ex_if.reg_write_reg === 1'b0  &&
             ex_if.mem_read_reg  === 1'b0  &&
             ex_if.mem_write_reg === 1'b0  &&
             ex_if.mem_to_reg    === 1'b0)
    ) else $error("SVA: EX_MEM_reg not cleared after reset");

endmodule
