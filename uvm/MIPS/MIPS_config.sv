package MIPS_config_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    class MIPS_prog_mem extends uvm_object;
        `uvm_object_utils(MIPS_prog_mem)

        logic [31:0] imem [0:255];
        logic [31:0] dmem [0:63];

        function new(string name = "MIPS_prog_mem");
            super.new(name);
            foreach (imem[i]) imem[i] = 32'b0;
            foreach (dmem[i]) dmem[i] = 32'b0;
        endfunction
    endclass

    class MIPS_config extends uvm_object;
        `uvm_object_utils(MIPS_config)

        virtual MIPS_if MIPS_vif;
        MIPS_prog_mem   prog_mem;

        function new(string name = "MIPS_config");
            super.new(name);
        endfunction
    endclass
endpackage
