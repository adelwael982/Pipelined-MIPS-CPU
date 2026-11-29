package MEM_sequencer_pkg;
    import uvm_pkg::*;
    import MEM_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class MEM_sequencer extends uvm_sequencer #(MEM_seq_item);
        `uvm_component_utils(MEM_sequencer)

        function new(string name = "MEM_sequencer", uvm_component parent = null);
            super.new(name, parent);
        endfunction
    endclass
endpackage
