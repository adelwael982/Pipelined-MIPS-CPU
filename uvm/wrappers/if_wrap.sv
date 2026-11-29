module if_wrap (IF_if.DUT if_if);
    i_f u_if (
        .pc_in     (if_if.pc_in),
        .ir        (if_if.ir),
        .pc_plus_4 (if_if.pc_plus_4)
    );

    always @(posedge if_if.clk) begin
        if (if_if.we) begin
            u_if.imem[if_if.pc_in] <= if_if.wdata;
        end
    end
endmodule
