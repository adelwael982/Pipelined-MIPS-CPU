module execute (
    input branch,jump,reg_wire,mem_to,mem_read,mem_write,
    input [1:0]alu_op,forward_a,forward_b,
    input [5:0] func,
    input  [31:0] a_in,b_in,sign_ex,aluout1,pc,aluout_exmem,writeback_memwb,writeback_wb,
    input [4:0] rs, rt, rd_in,
    output reg_wire_out,mem_to_out,mem_read_out,mem_write_out,branch_taken,
    output [4:0] rs_out,rt_out,rd_out,
    output reg [31:0] aluout,
    output [31:0]pc_next,
    output [31:0] b_out
);
wire [25:0]target;
wire zero;
wire [31:0] pc_plus4;
wire [31:0]a_reg,b_reg,b_fwd;
reg [1:0] alu_control;
localparam ADD = 2'b00,
           SUB = 2'b01,
           AND = 2'b10,
           OR  = 2'b11;

assign rd_out = rd_in;
assign rs_out = rs;
assign rt_out = rt;
assign b_out  = b_fwd;
assign reg_wire_out=reg_wire;
assign mem_to_out=mem_to;
assign mem_read_out=mem_read;
assign mem_write_out=mem_write;

assign pc_plus4=pc+4;

assign a_reg = (forward_a==2'b01) ? aluout_exmem :
               (forward_a==2'b10) ? writeback_memwb :
               (forward_a==2'b11) ? writeback_wb :
                                     a_in;

assign b_fwd = (forward_b==2'b01)    ? aluout_exmem :
               (forward_b==2'b10)    ? writeback_memwb :
               (forward_b==2'b11)    ? writeback_wb :
                                        b_in;
assign b_reg =(mem_read||mem_write) ? sign_ex : b_fwd;

assign target={rs,rt,sign_ex[15:0]};
assign branch_taken = jump || (branch && zero);

assign zero = (a_reg - b_reg == 0) ? 1 : 0;

assign pc_next = jump ?               {pc[31:28], target, 2'b00} :   // jump
                  (branch && zero)  ? aluout1                    :  // BEQ 
                                      pc_plus4;                   // default: sequential


always @(*) begin
    casex (alu_op)
       2'b00:alu_control=ADD;
       2'b10 : begin
       case(func)
    6'b100000: alu_control = ADD;
    6'b100010: alu_control = SUB;
    6'b100100: alu_control = AND;
    6'b100101: alu_control = OR; 
    default:   alu_control = ADD;
endcase
       end
    default: alu_control = ADD;
    endcase
end
always @(*) begin
    case (alu_control)
       ADD :begin aluout = a_reg + b_reg; end
       SUB : begin aluout = a_reg - b_reg; end
       AND : begin aluout = a_reg & b_reg;end
       OR : begin aluout = a_reg | b_reg; end
        default:begin aluout = a_reg + b_reg;end
    endcase
end
endmodule
