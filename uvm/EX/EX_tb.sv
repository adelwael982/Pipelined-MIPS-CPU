package EX_test_pkg;
    import uvm_pkg::*;
    import EX_config_pkg::*;
    import EX_env_pkg::*;
    import EX_sequences_pkg::*;
    `include "uvm_macros.svh"

    class EX_test extends uvm_test;
        `uvm_component_utils(EX_test)

        EX_env    env;
        EX_config cfg;

        EX_reset_seq    reset_seq;
        EX_directed_seq directed_seq;
        EX_random_seq   random_seq;

        function new(string name = "EX_test", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);

            cfg = EX_config::type_id::create("cfg");
            if (!uvm_config_db#(virtual EX_if)::get(this, "", "EX_IF", cfg.EX_vif))
                `uvm_fatal("build_phase", "TEST: Unable to get the virtual interface EX_IF")
            uvm_config_db#(EX_config)::set(this, "*", "CFG", cfg);

            env          = EX_env::type_id::create("env", this);
            reset_seq    = EX_reset_seq::type_id::create("reset_seq");
            directed_seq = EX_directed_seq::type_id::create("directed_seq");
            random_seq   = EX_random_seq::type_id::create("random_seq");
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            phase.raise_objection(this);

            `uvm_info("TEST", "Reset sequence", UVM_MEDIUM)
            reset_seq.start(env.agt.sqr);

            `uvm_info("TEST", "Directed sequence", UVM_MEDIUM)
            directed_seq.start(env.agt.sqr);

            `uvm_info("TEST", "Random sequence (ALU only)", UVM_MEDIUM)
            random_seq.start(env.agt.sqr);

            // let the last item reach the DUT and be sampled by the monitor
            repeat (2) @(posedge cfg.EX_vif.clk);

            phase.drop_objection(this);
        endtask
    endclass
endpackage
