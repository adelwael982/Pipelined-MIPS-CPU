package IF_sequencer_pkg;
    import uvm_pkg::*;
    import IF_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class IF_sequencer extends uvm_sequencer #(IF_seq_item);
        `uvm_component_utils(IF_sequencer)

        function new(string name = "IF_sequencer", uvm_component parent = null);
            super.new(name, parent);
        endfunction
    endclass
endpackage
