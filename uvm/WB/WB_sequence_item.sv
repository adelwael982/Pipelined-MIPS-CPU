package WB_seq_item_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    class WB_seq_item extends uvm_sequence_item;
        `uvm_object_utils(WB_seq_item)

        // Driven stimulus
        rand logic        rst_n;
        rand logic [4:0]  rd_in;
        rand logic        reg_write;
        rand logic        mem_to;
        rand logic [31:0] aluout_in;
        rand logic [31:0] mdr_in;
        rand logic        mem_read_idex;
        rand logic [4:0]  rd_idex;
        rand logic [4:0]  rs_ifid;
        rand logic [4:0]  rt_ifid;

        // Observed registered outputs from mem_wb
        logic [4:0]  rd_reg;
        logic        reg_write_reg;
        logic        mem_to_reg;
        logic [31:0] aluout_reg;
        logic [31:0] mdr_reg;

        // Observed outputs from write_back and hazard_detection
        logic        wen;
        logic [31:0] writeback;
        logic [4:0]  rd_addr;
        logic        stall;

        // Keep reset active-low rare during normal operation
        constraint con_rst_n {
            rst_n dist {1 := 95, 0 := 5};
        }

        // Distribute data across zero, positive, and negative ranges
        constraint con_data_dist {
            aluout_in dist {
                32'h00000000                  := 10,
                [32'h00000001 : 32'h7FFFFFFF] :/ 45,
                [32'h80000000 : 32'hFFFFFFFF] :/ 45
            };
            mdr_in dist {
                32'h00000000                  := 10,
                [32'h00000001 : 32'h7FFFFFFF] :/ 45,
                [32'h80000000 : 32'hFFFFFFFF] :/ 45
            };
        }

        // Keep register indices compact so hazard matches and RD_ADDR bins hit well
        constraint con_reg_range {
            rd_in   inside {[0:15]};
            rd_idex inside {[0:7]};
            rs_ifid inside {[0:7]};
            rt_ifid inside {[0:7]};
        }

        function new(string name = "WB_seq_item");
            super.new(name);
        endfunction

        function string convert2string();
            return $sformatf(
                "%s rst_n=%0b rd_in=%0d rw=%0b mt=%0b alu=%0h mdr=%0h | wen=%0b wb=%0h rd_addr=%0d stall=%0b",
                super.convert2string(), rst_n, rd_in, reg_write, mem_to, aluout_in, mdr_in,
                wen, writeback, rd_addr, stall);
        endfunction
    endclass
endpackage
