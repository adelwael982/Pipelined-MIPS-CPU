module ID_EX_reg(
    input clk,
    input rst_n,
    input stall,
    input branch_taken,

    input [31:0] a_in,
    input [31:0] b_in,
    input [31:0] sign_ex_in,
    input [31:0] aluout1_in,
    input [31:0] pc_in,

    input [4:0] rd_in,
    input [4:0] rs_in,
    input [4:0] rt_in,

    input [5:0] func_in,

    input reg_write,
    input mem_read,
    input mem_write,
    input mem_to,
    input alu_src,
    input branch,
    input jump,

    input [1:0] alu_op,

    output reg [31:0] a_out,
    output reg [31:0] b_out,
    output reg [31:0] sign_ex_out,
    output reg [31:0] aluout1_out,
    output reg [31:0] pc_out,

    output reg [4:0] rd_out,
    output reg [4:0] rs_out,
    output reg [4:0] rt_out,

    output reg [5:0] func,

    output reg reg_write_out,
    output reg mem_read_out,
    output reg mem_write_out,
    output reg mem_to_out,
    output reg alu_src_out,
    output reg branch_out,
    output reg jump_out,

    output reg [1:0] alu_op_out
);

wire flush;
assign flush = branch_taken || stall;

always @(posedge clk or negedge rst_n) begin

    // Asynchronous Reset
    if (!rst_n) begin

        a_out <= 32'd0;
        b_out <= 32'd0;
        sign_ex_out <= 32'd0;
        aluout1_out <= 32'd0;
        pc_out <= 32'd0;

        rd_out <= 5'd0;
        rs_out <= 5'd0;
        rt_out <= 5'd0;

        func <= 6'd0;

        reg_write_out <= 1'b0;
        mem_read_out <= 1'b0;
        mem_write_out <= 1'b0;
        mem_to_out <= 1'b0;
        alu_src_out <= 1'b0;
        branch_out <= 1'b0;
        jump_out <= 1'b0;

        alu_op_out <= 2'b00;

    end

    // Flush (Bubble)
    else if (flush) begin

        a_out <= 32'd0;
        b_out <= 32'd0;
        sign_ex_out <= 32'd0;
        aluout1_out <= 32'd0;
        pc_out <= 32'd0;

        rd_out <= 5'd0;
        rs_out <= 5'd0;
        rt_out <= 5'd0;

        func <= 6'd0;

        reg_write_out <= 1'b0;
        mem_read_out <= 1'b0;
        mem_write_out <= 1'b0;
        mem_to_out <= 1'b0;
        alu_src_out <= 1'b0;
        branch_out <= 1'b0;
        jump_out <= 1'b0;

        alu_op_out <= 2'b00;

    end

    // Normal Operation
    else begin

        a_out <= a_in;
        b_out <= b_in;
        sign_ex_out <= sign_ex_in;
        aluout1_out <= aluout1_in;
        pc_out <= pc_in;

        rd_out <= rd_in;
        rs_out <= rs_in;
        rt_out <= rt_in;

        func <= func_in;

        reg_write_out <= reg_write;
        mem_read_out <= mem_read;
        mem_write_out <= mem_write;
        mem_to_out <= mem_to;
        alu_src_out <= alu_src;
        branch_out <= branch;
        jump_out <= jump;

        alu_op_out <= alu_op;

    end

end

endmodule