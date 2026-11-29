package MEM_config_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    class MEM_config extends uvm_object;
        `uvm_object_utils(MEM_config)

        virtual MEM_if MEM_vif;
        uvm_active_passive_enum is_active = UVM_ACTIVE;

        function new(string name = "MEM_config");
            super.new(name);
        endfunction
    endclass
endpackage
