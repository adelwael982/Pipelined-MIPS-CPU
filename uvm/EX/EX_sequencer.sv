package EX_sequencer_pkg;
    import uvm_pkg::*;
    import EX_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class EX_sequencer extends uvm_sequencer #(EX_seq_item);
        `uvm_component_utils(EX_sequencer)

        function new(string name = "EX_sequencer", uvm_component parent = null);
            super.new(name, parent);
        endfunction
    endclass
endpackage
