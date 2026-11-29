package WB_test_pkg;
    import uvm_pkg::*;
    import WB_config_pkg::*;
    import WB_env_pkg::*;
    import WB_sequences_pkg::*;
    `include "uvm_macros.svh"

    class WB_test extends uvm_test;
        `uvm_component_utils(WB_test)

        WB_env    env;
        WB_config cfg;

        WB_reset_seq  reset_seq;
        WB_random_seq random_seq;

        function new(string name = "WB_test", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);

            cfg = WB_config::type_id::create("cfg");
            if (!uvm_config_db#(virtual WB_if)::get(this, "", "WB_IF", cfg.WB_vif))
                `uvm_fatal("build_phase", "TEST: Unable to get the virtual interface WB_IF")
            uvm_config_db#(WB_config)::set(this, "*", "CFG", cfg);

            env        = WB_env::type_id::create("env", this);
            reset_seq  = WB_reset_seq::type_id::create("reset_seq");
            random_seq = WB_random_seq::type_id::create("random_seq");
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            phase.raise_objection(this);

            `uvm_info("TEST", "Reset sequence", UVM_MEDIUM)
            reset_seq.start(env.agt.sqr);

            `uvm_info("TEST", "Random sequence", UVM_MEDIUM)
            random_seq.start(env.agt.sqr);

            // Let the last item reach the DUT and be sampled by the monitor
            repeat (2) @(posedge cfg.WB_vif.clk);

            phase.drop_objection(this);
        endtask
    endclass
endpackage
