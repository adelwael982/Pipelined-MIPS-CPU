module decode (
    input [31:0]ir,pc,write_back,
    input clk,wen,
    input branch,jump,reg_wire,mem_to,mem_read,mem_write,
    input [1:0]alu_op,
    input [4:0] waddr,
    output [4:0] rs_out,rt_out,rd_out,
    output branch_out,jump_out,reg_wire_out,mem_to_out,mem_read_out,mem_write_out,
    output [1:0]alu_op_out,
    output [5:0] func,
    output [15:0]offset_out,
    output[31:0]a_out,b_out,sign_ex,aluout1
);
    wire [4:0] rs, rt, rd_field, rt_field;
    wire [15:0] offset;
    wire [5:0] opcode;
    reg [31:0] rf [0:31];

    always @(posedge clk) begin
        if(wen && (waddr != 5'd0))
            rf[waddr] <= write_back;
    end

    assign opcode = ir[31:26];
    assign offset = ir[15:0];
    assign rd_field = ir[15:11];   // valid destination for R-type only
    assign rt_field = ir[20:16];   // valid destination for LW (I-type)
    assign rs = ir[25:21];
    assign rt = ir[20:16];
    // R-type opcode = 000000 -> use rd; everything else that writes back (LW) -> use rt
    assign rd_out = (opcode == 6'b000000) ? rd_field : rt_field;

    assign offset_out = offset;
    assign rs_out = rs;
    assign rt_out = rt;
    assign a_out = (rs == 5'd0) ? 32'b0 : rf[rs];
    assign sign_ex = {{16{offset[15]}}, offset};
    assign b_out = (rt == 5'd0) ? 32'b0 : rf[rt];
    assign aluout1 = pc + sign_ex;

    assign branch_out = branch;
    assign jump_out = jump;
    assign reg_wire_out = reg_wire;
    assign mem_to_out = mem_to;
    assign mem_read_out = mem_read;
    assign mem_write_out = mem_write;
    assign alu_op_out = alu_op;
    assign func = ir[5:0];
endmodule