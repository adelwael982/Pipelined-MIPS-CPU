module hazard_detection(
    input mem_read_idex,         
    input [4:0] rd_idex,         // its destination register
    input [4:0] rs_ifid, rt_ifid, // what the instruction in id needs
    output stall
);
    assign stall = mem_read_idex && 
                   ((rd_idex == rs_ifid) || (rd_idex == rt_ifid)) &&
                   (rd_idex != 0);  
endmodule
