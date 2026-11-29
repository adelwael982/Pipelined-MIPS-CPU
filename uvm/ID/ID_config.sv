package ID_config_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    class ID_config extends uvm_object;
        `uvm_object_utils(ID_config)

        virtual ID_if ID_vif;
        uvm_active_passive_enum is_active = UVM_ACTIVE;

        function new(string name = "ID_config");
            super.new(name);
        endfunction
    endclass
endpackage
