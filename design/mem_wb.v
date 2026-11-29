module mem_wb (
    input clk, rst_n,
    input  [4:0]  rd_in,
    input  reg_write, mem_to, 
    input [31:0] aluout_in,mdr_in,
    output reg [4:0]  rd_out,
    output reg reg_write_out, mem_to_out,
    output reg [31:0] aluout_out,mdr_out
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            reg_write_out <= 0;
            mem_to_out <= 0; aluout_out <= 0;
            mdr_out <= 0;
            rd_out <= 0;
        end else begin
            rd_out <= rd_in;
            reg_write_out <= reg_write;
            mem_to_out <= mem_to;
            aluout_out <= aluout_in;
            mdr_out <= mdr_in;
        end
    end
endmodule
