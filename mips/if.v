module i_f(
    input [31:0] pc_in,
    output [31:0] ir, pc_plus_4
);
    reg [31:0] imem [0:(1<<10)-1];

    assign ir = imem[pc_in];
    assign pc_plus_4 = pc_in + 4;
endmodule