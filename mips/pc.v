module PC_reg(
    input clk, rst_n, stall,
    input  [31:0] pc_next,
    output reg [31:0] pc
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            pc <= 32'b0;
        else if (!stall)          // only update if NOT stalling
            pc <= pc_next;
        // if stall is high, PC simply keeps its old value — no assignment happens
    end
endmodule
