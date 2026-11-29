package EX_config_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    class EX_config extends uvm_object;
        `uvm_object_utils(EX_config)

        virtual EX_if EX_vif;
        uvm_active_passive_enum is_active = UVM_ACTIVE;

        function new(string name = "EX_config");
            super.new(name);
        endfunction
    endclass
endpackage
