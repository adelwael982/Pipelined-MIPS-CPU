package ID_sequencer_pkg;
    import uvm_pkg::*;
    import ID_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class ID_sequencer extends uvm_sequencer #(ID_seq_item);
        `uvm_component_utils(ID_sequencer)

        function new(string name = "ID_sequencer", uvm_component parent = null);
            super.new(name, parent);
        endfunction
    endclass
endpackage
