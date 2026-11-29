module mem_cpu (
    input [31:0] aluout_in,b_in,
    input [4:0] rd_in,
    input reg_wire,clk,mem_to,mem_read,mem_write,
    output [31:0] aluout_out,mdr,
    output reg [31:0] console_out,
    output reg_wire_out,mem_to_out,
    output reg halt,console_valid,
    output [4:0]rd_out
);
   reg [31:0] dmem [0:(1<<10)-1];
    assign aluout_out=aluout_in;
    assign rd_out=rd_in;
    assign reg_wire_out=reg_wire;
    assign mem_to_out=mem_to;
localparam HALT_ADDR = 32'h000003FE;  //  reserved address
localparam CONSOLE_ADDR = 32'h000003FF; // resereved address console

initial begin
    console_out   = 32'b0;
    console_valid = 1'b0;
    halt          = 1'b0;
end

always @(posedge clk) begin
    console_valid <= 0;  
    if (mem_write) begin
        if (aluout_in == CONSOLE_ADDR) begin
            console_out  <= b_in;
            console_valid <= 1;
        end
        else if (aluout_in == HALT_ADDR) begin
            halt <= 1;              // just raise a flag — CPU itself doesn't need to "stop"
        end
        else begin
            dmem[aluout_in] <= b_in;
            console_valid<=0;
        end
    end
end
    assign mdr = dmem[aluout_in];

endmodule
