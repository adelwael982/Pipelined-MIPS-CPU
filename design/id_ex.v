module ID_EX_reg(
    input clk, rst_n, stall,branch_taken,   // flush = bubble injection signal
    input  [31:0] a_in, b_in,sign_ex_in,aluout1_in,pc_in,
    input  [4:0]  rd_in, rs_in, rt_in,
    input [5:0] func_in,
    input  reg_write, mem_read, mem_write, mem_to, alu_src,branch,jump,
    input  [1:0] alu_op,
    output reg [31:0] a_out, b_out,sign_ex_out,aluout1_out,pc_out,
    output reg [4:0]  rd_out, rs_out, rt_out,
    output reg [5:0] func,
    output reg reg_write_out, mem_read_out, mem_write_out, mem_to_out, alu_src_out,branch_out,jump_out,
    output reg [1:0] alu_op_out
);
wire flush;
assign flush=branch_taken||stall;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            // asynchronous reset: clear all control and data outputs
            reg_write_out <= 0; mem_read_out <= 0; mem_write_out <= 0;
            mem_to_out <= 0; alu_src_out <= 0; alu_op_out <= 0;
            branch_out <= 0; jump_out <= 0;
            a_out <= 0; b_out <= 0; sign_ex_out <= 0; aluout1_out <= 0; pc_out <= 0;
            rd_out <= 0; rs_out <= 0; rt_out <= 0; func <= 0;
        end else if (flush) begin
            // synchronous bubble injection on stall or taken branch
            reg_write_out <= 0; mem_read_out <= 0; mem_write_out <= 0;
            mem_to_out <= 0; alu_src_out <= 0; alu_op_out <= 0;
            branch_out <= 0; jump_out <= 0;
            a_out <= 0; b_out <= 0; sign_ex_out <= 0; aluout1_out <= 0; pc_out <= 0;
            rd_out <= 0; rs_out <= 0; rt_out <= 0; func <= 0;
        end else begin
            a_out <= a_in; b_out <= b_in;
            sign_ex_out <= sign_ex_in; aluout1_out <= aluout1_in; pc_out <= pc_in;
            rd_out <= rd_in; rs_out <= rs_in; rt_out <= rt_in; func <= func_in;
            reg_write_out <= reg_write; mem_read_out <= mem_read;
            mem_write_out <= mem_write; mem_to_out <= mem_to;
            alu_src_out <= alu_src; alu_op_out <= alu_op;
            branch_out <= branch; jump_out <= jump;
        end
    end
endmodule
