package mips_program_pkg;
    import MIPS_config_pkg::*;

    function void load_mips_program(MIPS_prog_mem prog_mem, bit fwd_test, bit rand_test);
        static logic [5:0] funcs [4] = '{6'b100000, 6'b100010, 6'b100100, 6'b100101};
        logic [4:0] rs, rt, rd;
        logic [3:0] d_idx;
        int kind, pc;

        foreach (prog_mem.imem[i]) prog_mem.imem[i] = 32'b0;
        foreach (prog_mem.dmem[i]) prog_mem.dmem[i] = 32'b0;

        if (rand_test) begin
            // Random program constants and base registers
            for (int i = 0; i < 16; i++)
                prog_mem.dmem[i] = $urandom_range(1, 50);
            prog_mem.dmem[4] = 32'h000003FF; // CONSOLE_ADDR
            prog_mem.dmem[5] = 32'h000003FE; // HALT_ADDR

            prog_mem.imem[0]  = {6'b100011, 5'd0, 5'd1, 16'd0}; // lw $1, 0($0)
            prog_mem.imem[4]  = {6'b100011, 5'd0, 5'd2, 16'd1}; // lw $2, 1($0)
            prog_mem.imem[8]  = {6'b100011, 5'd0, 5'd3, 16'd2}; // lw $3, 2($0)
            prog_mem.imem[12] = {6'b100011, 5'd0, 5'd5, 16'd4}; // lw $5, 4($0) = CONSOLE_ADDR
            prog_mem.imem[16] = {6'b100011, 5'd0, 5'd6, 16'd5}; // lw $6, 5($0) = HALT_ADDR

            pc = 20;
            for (int k = 0; k < 35; k++) begin
                kind  = $urandom_range(0, 9);
                rs    = $urandom_range(1, 4);
                rt    = $urandom_range(1, 4);
                rd    = $urandom_range(1, 4);
                d_idx = $urandom_range(8, 15);

                if (kind <= 4) begin
                    // R-type (add, sub, and, or)
                    prog_mem.imem[pc] = {6'b000000, rs, rt, rd, 5'd0, funcs[$urandom_range(0, 3)]};
                end else if (kind <= 6) begin
                    // lw from safe dmem[8..15]
                    prog_mem.imem[pc] = {6'b100011, 5'd0, rt, 12'd0, d_idx};
                end else if (kind <= 8) begin
                    // sw to safe dmem[8..15]
                    prog_mem.imem[pc] = {6'b101011, 5'd0, rt, 12'd0, d_idx};
                end else begin
                    // Forward beq (+8 skips next instr, never loops back)
                    prog_mem.imem[pc] = {6'b000100, rs, rt, 16'd8};
                end
                pc = pc + 4;
            end

            // Print $1, clear console_valid, and halt
            prog_mem.imem[pc]     = {6'b101011, 5'd5, 5'd1, 16'd0};
            prog_mem.imem[pc + 4] = {6'b101011, 5'd0, 5'd0, 16'd20};
            prog_mem.imem[pc + 8] = {6'b101011, 5'd6, 5'd0, 16'd0};
            prog_mem.imem[pc + 12] = {6'b000010, 26'((pc + 12) >> 2)};
        end else if (fwd_test) begin
            // Forwarding and load-use hazard test constants
            prog_mem.dmem[0]  = 32'd10;
            prog_mem.dmem[1]  = 32'd3;
            prog_mem.dmem[2]  = 32'd7;
            prog_mem.dmem[4]  = 32'h000003FF; // CONSOLE_ADDR
            prog_mem.dmem[5]  = 32'h000003FE; // HALT_ADDR
            prog_mem.dmem[10] = 32'd42;

            // Load base registers
            prog_mem.imem[0]   = {6'b100011, 5'd0, 5'd1, 16'd0};  // lw $1, 0($0)  = 10
            prog_mem.imem[4]   = {6'b100011, 5'd0, 5'd2, 16'd1};  // lw $2, 1($0)  = 3
            prog_mem.imem[8]   = {6'b100011, 5'd0, 5'd3, 16'd2};  // lw $3, 2($0)  = 7
            prog_mem.imem[12]  = {6'b100011, 5'd0, 5'd5, 16'd4};  // lw $5, 4($0)  = CONSOLE_ADDR
            prog_mem.imem[16]  = {6'b100011, 5'd0, 5'd6, 16'd5};  // lw $6, 5($0)  = HALT_ADDR

            // 2'b01 EX/MEM forwarding (rs, rt, and sw b_fwd)
            prog_mem.imem[20]  = {6'b000000, 5'd1, 5'd2, 5'd10, 5'd0, 6'b100000}; // add $10, $1, $2   = 13
            prog_mem.imem[24]  = {6'b000000, 5'd10, 5'd3, 5'd11, 5'd0, 6'b100000}; // add $11, $10, $3 = 20 (fwd_a=01)
            prog_mem.imem[28]  = {6'b000000, 5'd1, 5'd11, 5'd12, 5'd0, 6'b100010}; // sub $12, $1, $11 = -10 (fwd_b=01)
            prog_mem.imem[32]  = {6'b101011, 5'd5, 5'd12, 16'd0};                 // sw  $12, 0($5)   (fwd_b=01 b_fwd)
            prog_mem.imem[36]  = {6'b101011, 5'd0, 5'd0, 16'd20};                 // sw  $0, 20($0)   (clear console_valid)

            // 2'b10 MEM/WB forwarding (rs, rt, and sw b_fwd)
            prog_mem.imem[40]  = {6'b000000, 5'd1, 5'd3, 5'd13, 5'd0, 6'b100000}; // add $13, $1, $3   = 17
            prog_mem.imem[44]  = {6'b000000, 5'd2, 5'd0, 5'd14, 5'd0, 6'b100101}; // or  $14, $2, $0   = 3
            prog_mem.imem[48]  = {6'b000000, 5'd13, 5'd1, 5'd15, 5'd0, 6'b100100}; // and $15, $13, $1 = 0 (fwd_a=10)
            prog_mem.imem[52]  = {6'b000000, 5'd2, 5'd14, 5'd16, 5'd0, 6'b100000}; // add $16, $2, $14 = 6 (fwd_b=10)
            prog_mem.imem[56]  = {6'b000000, 5'd1, 5'd2, 5'd17, 5'd0, 6'b100101}; // or  $17, $1, $2   = 11
            prog_mem.imem[60]  = {6'b101011, 5'd5, 5'd16, 16'd0};                 // sw  $16, 0($5)   (fwd_b=10 b_fwd)
            prog_mem.imem[64]  = {6'b101011, 5'd0, 5'd0, 16'd20};                 // sw  $0, 20($0)   (clear console_valid)

            // 2'b11 WB forwarding (rs, rt, and sw b_fwd)
            prog_mem.imem[68]  = {6'b000000, 5'd1, 5'd2, 5'd18, 5'd0, 6'b100000}; // add $18, $1, $2   = 13
            prog_mem.imem[72]  = {6'b000000, 5'd2, 5'd3, 5'd19, 5'd0, 6'b100000}; // add $19, $2, $3   = 10
            prog_mem.imem[76]  = {6'b000000, 5'd1, 5'd3, 5'd20, 5'd0, 6'b100000}; // add $20, $1, $3   = 17
            prog_mem.imem[80]  = {6'b000000, 5'd18, 5'd1, 5'd21, 5'd0, 6'b100000}; // add $21, $18, $1 = 23 (fwd_a=11)
            prog_mem.imem[84]  = {6'b000000, 5'd1, 5'd19, 5'd22, 5'd0, 6'b100010}; // sub $22, $1, $19 = 0 (fwd_b=11)
            prog_mem.imem[88]  = {6'b101011, 5'd5, 5'd20, 16'd0};                 // sw  $20, 0($5)   (fwd_b=11 b_fwd)
            prog_mem.imem[92]  = {6'b101011, 5'd0, 5'd0, 16'd20};                 // sw  $0, 20($0)   (clear console_valid)

            // Load-use hazards on rs and rt
            prog_mem.imem[96]  = {6'b100011, 5'd0, 5'd23, 16'd10};                // lw  $23, 10($0)  = 42
            prog_mem.imem[100] = {6'b000000, 5'd23, 5'd1, 5'd24, 5'd0, 6'b100000}; // add $24, $23, $1 = 52 (stall rs)
            prog_mem.imem[104] = {6'b100011, 5'd0, 5'd25, 16'd10};                // lw  $25, 10($0)  = 42
            prog_mem.imem[108] = {6'b000000, 5'd24, 5'd25, 5'd26, 5'd0, 6'b100010}; // sub $26, $24, $25 = 10 (stall rt)
            prog_mem.imem[112] = {6'b101011, 5'd5, 5'd26, 16'd0};                 // sw  $26, 0($5)   = 10
            prog_mem.imem[116] = {6'b101011, 5'd0, 5'd0, 16'd20};                 // sw  $0, 20($0)   (clear console_valid)

            // lw followed immediately by sw of the same register
            prog_mem.imem[120] = {6'b100011, 5'd0, 5'd27, 16'd10};                // lw  $27, 10($0)  = 42
            prog_mem.imem[124] = {6'b101011, 5'd5, 5'd27, 16'd0};                 // sw  $27, 0($5)   = 42 (lw->sw hazard)
            prog_mem.imem[128] = {6'b101011, 5'd0, 5'd0, 16'd20};                 // sw  $0, 20($0)   (clear console_valid)

            // beq right after ALU result (not taken, then taken)
            prog_mem.imem[132] = {6'b000000, 5'd1, 5'd2, 5'd28, 5'd0, 6'b100000}; // add $28, $1, $2  = 13
            prog_mem.imem[136] = {6'b000100, 5'd28, 5'd1, 16'd8};                 // beq $28, $1, +8  (13 != 10, not taken)
            prog_mem.imem[140] = {6'b000000, 5'd28, 5'd2, 5'd29, 5'd0, 6'b100010}; // sub $29, $28, $2 = 10
            prog_mem.imem[144] = {6'b000100, 5'd29, 5'd1, 16'd8};                 // beq $29, $1, +8  (10 == 10, taken -> 152)
            prog_mem.imem[148] = {6'b000000, 5'd1, 5'd2, 5'd29, 5'd0, 6'b100000}; // add $29, $1, $2  (skipped)

            // beq right after lw (load-use hazard + branch)
            prog_mem.imem[152] = {6'b100011, 5'd0, 5'd30, 16'd10};                // lw  $30, 10($0)  = 42
            prog_mem.imem[156] = {6'b000100, 5'd30, 5'd23, 16'd8};                // beq $30, $23, +8 (42 == 42, taken -> 164)
            prog_mem.imem[160] = {6'b000000, 5'd1, 5'd2, 5'd30, 5'd0, 6'b100000}; // add $30, $1, $2  (skipped)

            // Halt
            prog_mem.imem[164] = {6'b101011, 5'd6, 5'd0, 16'd0};                  // sw  $0, 0($6) -> HALT
            prog_mem.imem[168] = {6'b000010, 26'd42};                             // j   42 -> self-loop (PC=168)
        end else begin
            // Data memory constants for Fibonacci(10)
            prog_mem.dmem[0] = 32'd0;          // F(0) = 0
            prog_mem.dmem[1] = 32'd1;          // F(1) = 1
            prog_mem.dmem[2] = 32'd10;         // N = 10 terms
            prog_mem.dmem[3] = 32'd1;          // constant 1
            prog_mem.dmem[4] = 32'h000003FF;   // CONSOLE_ADDR
            prog_mem.dmem[5] = 32'h000003FE;   // HALT_ADDR

            // Instruction memory: Fibonacci(10) program (word-aligned byte PC)
            prog_mem.imem[0]  = {6'b100011, 5'd0, 5'd1, 16'd0};              // lw  $1, 0($0)   -> a = 0
            prog_mem.imem[4]  = {6'b100011, 5'd0, 5'd2, 16'd1};              // lw  $2, 1($0)   -> b = 1
            prog_mem.imem[8]  = {6'b100011, 5'd0, 5'd3, 16'd2};              // lw  $3, 2($0)   -> count = 10
            prog_mem.imem[12] = {6'b100011, 5'd0, 5'd4, 16'd3};              // lw  $4, 3($0)   -> one = 1
            prog_mem.imem[16] = {6'b100011, 5'd0, 5'd5, 16'd4};              // lw  $5, 4($0)   -> CONSOLE_ADDR
            prog_mem.imem[20] = {6'b100011, 5'd0, 5'd6, 16'd5};              // lw  $6, 5($0)   -> HALT_ADDR
            // LOOP (PC = 24):
            prog_mem.imem[24] = {6'b000100, 5'd3, 5'd0, 16'd32};             // beq $3, $0, +32 -> DONE (PC=56)
            prog_mem.imem[28] = {6'b101011, 5'd5, 5'd1, 16'd0};              // sw  $1, 0($5)   -> print a
            prog_mem.imem[32] = {6'b000000, 5'd1, 5'd2, 5'd7, 5'd0, 6'b100000}; // add $7, $1, $2 -> next = a + b
            prog_mem.imem[36] = {6'b000000, 5'd2, 5'd0, 5'd1, 5'd0, 6'b100101}; // or  $1, $2, $0 -> a = b
            prog_mem.imem[40] = {6'b000000, 5'd7, 5'd7, 5'd2, 5'd0, 6'b100100}; // and $2, $7, $7 -> b = next
            prog_mem.imem[44] = {6'b000000, 5'd3, 5'd4, 5'd3, 5'd0, 6'b100010}; // sub $3, $3, $4 -> count--
            prog_mem.imem[48] = {6'b101011, 5'd0, 5'd2, 16'd10};             // sw  $2, 10($0)  -> store b, clear console_valid
            prog_mem.imem[52] = {6'b000010, 26'd6};                          // j   6           -> LOOP (PC=24)
            // DONE (PC = 56):
            prog_mem.imem[56] = {6'b100011, 5'd0, 5'd8, 16'd10};             // lw  $8, 10($0)  -> load last b
            prog_mem.imem[60] = {6'b000000, 5'd8, 5'd0, 5'd8, 5'd0, 6'b100000}; // add $8, $8, $0 -> load-use stall
            prog_mem.imem[64] = {6'b101011, 5'd6, 5'd0, 16'd0};              // sw  $0, 0($6)   -> HALT_ADDR
            prog_mem.imem[68] = {6'b000010, 26'd17};                         // j   17          -> self-loop (PC=68)
        end
    endfunction
endpackage