module forward_unit (
    input [4:0] rs_idex, rt_idex,
    input [4:0] rd_exmem, rd_memwb, rd_wb,
    input regwrite_exmem, regwrite_memwb, regwrite_wb,
    output [1:0] forward_a, forward_b
);

assign forward_a = (regwrite_exmem && (rd_exmem!=0) && (rd_exmem==rs_idex)) ? 2'b01 :
                   (regwrite_memwb && (rd_memwb!=0) && (rd_memwb==rs_idex)) ? 2'b10 :
                   (regwrite_wb    && (rd_wb!=0)    && (rd_wb==rs_idex))    ? 2'b11 :
                                                                              2'b00;

assign forward_b = (regwrite_exmem && (rd_exmem!=0) && (rd_exmem==rt_idex)) ? 2'b01 :
                   (regwrite_memwb && (rd_memwb!=0) && (rd_memwb==rt_idex)) ? 2'b10 :
                   (regwrite_wb    && (rd_wb!=0)    && (rd_wb==rt_idex))    ? 2'b11 :
                                                                              2'b00;

endmodule