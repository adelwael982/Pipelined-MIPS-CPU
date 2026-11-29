package MIPS_sequencer_pkg;
    import uvm_pkg::*;
    import MIPS_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class MIPS_sequencer extends uvm_sequencer #(MIPS_seq_item);
        `uvm_component_utils(MIPS_sequencer)

        function new(string name = "MIPS_sequencer", uvm_component parent = null);
            super.new(name, parent);
        endfunction
    endclass
endpackage
