package MEM_test_pkg;
    import uvm_pkg::*;
    import MEM_config_pkg::*;
    import MEM_env_pkg::*;
    import MEM_sequences_pkg::*;
    `include "uvm_macros.svh"

    class MEM_test extends uvm_test;
        `uvm_component_utils(MEM_test)

        MEM_env    env;
        MEM_config cfg;

        MEM_reset_seq  reset_seq;
        MEM_init_seq   init_seq;
        MEM_random_seq random_seq;

        function new(string name = "MEM_test", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);

            cfg = MEM_config::type_id::create("cfg");
            if (!uvm_config_db#(virtual MEM_if)::get(this, "", "MEM_IF", cfg.MEM_vif))
                `uvm_fatal("build_phase", "TEST: Unable to get the virtual interface MEM_IF")
            uvm_config_db#(MEM_config)::set(this, "*", "CFG", cfg);

            env        = MEM_env::type_id::create("env", this);
            reset_seq  = MEM_reset_seq::type_id::create("reset_seq");
            init_seq   = MEM_init_seq::type_id::create("init_seq");
            random_seq = MEM_random_seq::type_id::create("random_seq");
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            phase.raise_objection(this);

            `uvm_info("TEST", "Reset sequence", UVM_MEDIUM)
            reset_seq.start(env.agt.sqr);

            `uvm_info("TEST", "Init sequence", UVM_MEDIUM)
            init_seq.start(env.agt.sqr);

            `uvm_info("TEST", "Random sequence", UVM_MEDIUM)
            random_seq.start(env.agt.sqr);

            // Let the last item reach the DUT and be sampled by the monitor
            repeat (2) @(posedge cfg.MEM_vif.clk);

            phase.drop_objection(this);
        endtask
    endclass
endpackage
