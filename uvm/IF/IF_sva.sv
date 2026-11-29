module IF_sva (IF_if.DUT if_if);

    // pc_plus_4 is combinational: it must always be pc_in + 4
    always_comb begin
        pc_plus_4_check: assert #0 (if_if.pc_plus_4 === (if_if.pc_in + 32'd4))
            else $error("SVA: pc_plus_4=%0h but pc_in=%0h", if_if.pc_plus_4, if_if.pc_in);
    end

    // write in the previous cycle -> reading the same address now returns that data
    ir_check: assert property (@(posedge if_if.clk)
        ($past(if_if.we) && (if_if.pc_in == $past(if_if.pc_in)))
        |-> (if_if.ir == $past(if_if.wdata)))
        else $error("SVA: ir=%0h but data written last cycle was %0h", if_if.ir, $past(if_if.wdata));

endmodule