package WB_config_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    class WB_config extends uvm_object;
        `uvm_object_utils(WB_config)

        virtual WB_if WB_vif;
        uvm_active_passive_enum is_active = UVM_ACTIVE;

        function new(string name = "WB_config");
            super.new(name);
        endfunction
    endclass
endpackage
