module ex_mem (
    input clk, rst_n,
    input  [31:0]  b_in,
    input  [4:0]  rd_in,
    input  reg_write, mem_read, mem_write, mem_to,
    input [31:0] aluout_in,
    output reg [31:0]  b_out,
    output reg [4:0]  rd_out,
    output reg reg_write_out, mem_read_out, mem_write_out, mem_to_out,
    output reg [31:0] aluout_out
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            reg_write_out <= 0; mem_read_out <= 0; mem_write_out <= 0;
            mem_to_out <= 0; aluout_out <= 0;
            b_out <= 0; rd_out <= 0;
        end else begin
            b_out <= b_in;
            rd_out <= rd_in;
            reg_write_out <= reg_write; mem_read_out <= mem_read;
            mem_write_out <= mem_write; mem_to_out <= mem_to;
            aluout_out <= aluout_in;
        end
    end
endmodule

