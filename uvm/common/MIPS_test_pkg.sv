package MIPS_test_pkg;
    import uvm_pkg::*;
    import IF_env_pkg::*;
    import ID_env_pkg::*;
    import EX_env_pkg::*;
    import MEM_env_pkg::*;
    import WB_env_pkg::*;
    import MIPS_env_pkg::*;
    `include "uvm_macros.svh"

    class MIPS_test extends uvm_test;
        `uvm_component_utils(MIPS_test)

        IF_env  if_env;
        ID_env  id_env;
        EX_env  ex_env;
        MEM_env mem_env;
        WB_env  wb_env;
        MIPS_env mips_env;

        function new(string name = "MIPS_test", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);

            // TODO: retrieve virtual interfaces and configuration objects.
            // TODO: set per-environment configuration through uvm_config_db.

            if_env  = IF_env ::type_id::create("if_env", this);
            id_env  = ID_env ::type_id::create("id_env", this);
            ex_env  = EX_env ::type_id::create("ex_env", this);
            mem_env = MEM_env::type_id::create("mem_env", this);
            wb_env  = WB_env ::type_id::create("wb_env", this);
            mips_env = MIPS_env::type_id::create("mips_env", this);
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            phase.raise_objection(this);

            // TODO: run stage-level sequences and/or integration program sequence.
            // Keep stage unit tests and full-CPU tests independently selectable.

            phase.drop_objection(this);
        endtask
    endclass
endpackage
