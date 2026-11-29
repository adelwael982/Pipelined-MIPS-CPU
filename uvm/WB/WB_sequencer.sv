package WB_sequencer_pkg;
    import uvm_pkg::*;
    import WB_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class WB_sequencer extends uvm_sequencer #(WB_seq_item);
        `uvm_component_utils(WB_sequencer)

        function new(string name = "WB_sequencer", uvm_component parent = null);
            super.new(name, parent);
        endfunction
    endclass
endpackage
