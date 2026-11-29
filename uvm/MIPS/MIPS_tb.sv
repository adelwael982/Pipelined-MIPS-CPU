package MIPS_test_pkg;
    import uvm_pkg::*;
    import MIPS_config_pkg::*;
    import MIPS_env_pkg::*;
    import MIPS_sequences_pkg::*;
    `include "uvm_macros.svh"

    class MIPS_test extends uvm_test;
        `uvm_component_utils(MIPS_test)

        MIPS_env       env;
        MIPS_config    cfg;
        MIPS_reset_seq reset_seq;
        MIPS_fib_seq   fib_seq;

        function new(string name = "MIPS_test", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);

            cfg = MIPS_config::type_id::create("cfg");
            if (!uvm_config_db#(virtual MIPS_if)::get(this, "", "MIPS_IF", cfg.MIPS_vif))
                `uvm_fatal("build_phase", "TEST: Unable to get the virtual interface MIPS_IF")
            uvm_config_db#(MIPS_config)::set(this, "*", "CFG", cfg);

            env       = MIPS_env::type_id::create("env", this);
            reset_seq = MIPS_reset_seq::type_id::create("reset_seq");
            fib_seq   = MIPS_fib_seq::type_id::create("fib_seq");
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            phase.raise_objection(this);

            `uvm_info("TEST", "Reset sequence", UVM_MEDIUM)
            reset_seq.start(env.agt.sqr);

            `uvm_info("TEST", "Fibonacci sequence", UVM_MEDIUM)
            fib_seq.start(env.agt.sqr);

            repeat (2) @(posedge cfg.MIPS_vif.clk);

            phase.drop_objection(this);
        endtask
    endclass
endpackage
