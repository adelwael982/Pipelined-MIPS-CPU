module IF_ID_reg(
    input clk, rst_n, stall, branch_taken,     
    input  [31:0] ir_in, pc_in,
    output reg [31:0] ir_out, pc_out
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ir_out <= 0; pc_out <= 0;
        end else if (branch_taken) begin
            ir_out <= 0; pc_out <= 0;   // bubble — force to NOP-equivalent
        end else if (!stall) begin
            ir_out <= ir_in;
            pc_out <= pc_in;
        end
    end
endmodule