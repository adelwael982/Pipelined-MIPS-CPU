module write_back (
    input mem_to,reg_wire,
    input [31:0] aluout,mdr,
    input [4:0] rd_in,
    output wen,
    output [31:0]writeback,
    output [4:0] rd_addr
);
assign wen = reg_wire; 
assign writeback = mem_to ? mdr : aluout;
assign rd_addr = rd_in;
endmodule
