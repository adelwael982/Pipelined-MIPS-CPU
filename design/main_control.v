module main_control (
    input [31:0] ir,
    output reg branch,jump,reg_wire,mem_to,mem_read,alu_src,mem_write,
    output reg [1:0]alu_op
);
wire [5:0]opcode;
assign opcode= ir[31:26];
    always @(*) begin
    case(opcode)
        6'b000000: begin // R-type / ALU
            reg_wire=1; mem_read=0; mem_write=0; mem_to=0;
            alu_src=0; branch=0; jump=0; alu_op=2'b10;
        end
        6'b100011: begin // LW
            reg_wire=1; mem_read=1; mem_write=0; mem_to=1;
            alu_src=1; branch=0; jump=0; alu_op=2'b00;
        end
        6'b101011: begin // SW
            reg_wire=0; mem_read=0; mem_write=1; mem_to=1'bx;
            alu_src=1; branch=0; jump=0; alu_op=2'b00;
        end
        6'b000100: begin // BEQ
            reg_wire=0; mem_read=0; mem_write=0; mem_to=1'bx;
            alu_src=1'bx; branch=1; jump=0; alu_op=2'bxx;
        end
        6'b000010: begin // J
            reg_wire=0; mem_read=0; mem_write=0; mem_to=1'bx;
            alu_src=1'bx; branch=0; jump=1; alu_op=2'bxx;
        end
        default: begin
            reg_wire=0; mem_read=0; mem_write=0; mem_to=0;
            alu_src=0; branch=0; jump=0; alu_op=2'b00;
        end
    endcase
end
endmodule
