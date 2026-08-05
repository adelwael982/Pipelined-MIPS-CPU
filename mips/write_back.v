module write_back (
    input mem_to,reg_wire,
    input [31:0] aluout,mdr,
    input [4:0] rd_in,
    output wen,
    output [31:0]writeback,
    output [4:0] rd_addr
);
assign wen = reg_wire; 
assign write_back = mem_to ? aluout : mdr;
assign rd_in=rd_addr;
endmodule
