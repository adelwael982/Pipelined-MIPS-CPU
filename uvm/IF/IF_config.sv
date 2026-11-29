package IF_config_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    class IF_config extends uvm_object;
        `uvm_object_utils(IF_config)

        virtual IF_if IF_vif;
        uvm_active_passive_enum is_active = UVM_ACTIVE;

        function new(string name = "IF_config");
            super.new(name);
        endfunction
    endclass
endpackage
