package MEM_seq_item_pkg;
    import uvm_pkg::*;
    import MEM_shared_pkg::*;
    `include "uvm_macros.svh"

    class MEM_seq_item extends uvm_sequence_item;
        `uvm_object_utils(MEM_seq_item)

        // Driven stimulus
        rand logic        rst_n;
        rand logic [31:0] aluout_in;
        rand logic [31:0] b_in;
        rand logic [4:0]  rd_in;
        rand logic        reg_write;
        rand logic        mem_to;
        rand logic        mem_read;
        rand logic        mem_write;

        // Observed combinational and memory-mapped outputs from mem_cpu
        logic [31:0] aluout_out;
        logic [31:0] mdr;
        logic [4:0]  rd_out;
        logic        reg_write_comb;
        logic        mem_to_comb;
        logic [31:0] console_out;
        logic        console_valid;
        logic        halt;

        // Observed registered outputs from mem_wb
        logic [31:0] aluout_reg;
        logic [31:0] mdr_reg;
        logic [4:0]  rd_reg;
        logic        reg_write_reg;
        logic        mem_to_reg;

        // Keep reset active-low rare during normal operation
        constraint con_rst_n {
            rst_n dist {1 := 95, 0 := 5};
        }

        // Constrain address to initialized DMEM [0:15], HALT_ADDR, and CONSOLE_ADDR
        constraint con_addr_bounds {
            aluout_in dist {
                [32'h00000000 : 32'h0000000F] := 70,
                HALT_ADDR                     := 15,
                CONSOLE_ADDR                  := 15
            };
        }

        // Distribute write data across zero, positive, and negative ranges
        constraint con_b_in_dist {
            b_in dist {
                32'h00000000                  := 10,
                [32'h00000001 : 32'h7FFFFFFF] := 45,
                [32'h80000000 : 32'hFFFFFFFF] := 45
            };
        }

        // Never assert mem_read and mem_write simultaneously
        constraint con_mem_rw_mutex {
            !(mem_read && mem_write);
        }

        function new(string name = "MEM_seq_item");
            super.new(name);
        endfunction

        function string convert2string();
            return $sformatf(
                "%s rst_n=%0b addr=%0h b_in=%0h rd_in=%0d rw=%0b mt=%0b mr=%0b mw=%0b | mdr=%0h c_out=%0h c_val=%0b halt=%0b",
                super.convert2string(), rst_n, aluout_in, b_in, rd_in,
                reg_write, mem_to, mem_read, mem_write,
                mdr, console_out, console_valid, halt);
        endfunction
    endclass
endpackage
