package ID_test_pkg;
    import uvm_pkg::*;
    import ID_config_pkg::*;
    import ID_env_pkg::*;
    import ID_sequences_pkg::*;
    `include "uvm_macros.svh"

    class ID_test extends uvm_test;
        `uvm_component_utils(ID_test)

        ID_env    env;
        ID_config cfg;

        ID_reset_seq    reset_seq;
        ID_directed_seq directed_seq;
        ID_random_seq   random_seq;

        function new(string name = "ID_test", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);

            cfg = ID_config::type_id::create("cfg");
            if (!uvm_config_db#(virtual ID_if)::get(this, "", "ID_IF", cfg.ID_vif))
                `uvm_fatal("build_phase", "TEST: Unable to get the virtual interface ID_IF")
            uvm_config_db#(ID_config)::set(this, "*", "CFG", cfg);

            env          = ID_env::type_id::create("env", this);
            reset_seq    = ID_reset_seq::type_id::create("reset_seq");
            directed_seq = ID_directed_seq::type_id::create("directed_seq");
            random_seq   = ID_random_seq::type_id::create("random_seq");
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            phase.raise_objection(this);

            `uvm_info("TEST", "Reset sequence", UVM_MEDIUM)
            reset_seq.start(env.agt.sqr);

            `uvm_info("TEST", "Directed sequence", UVM_MEDIUM)
            directed_seq.start(env.agt.sqr);

            `uvm_info("TEST", "Random sequence (all opcodes/functs)", UVM_MEDIUM)
            random_seq.start(env.agt.sqr);

            // let the last item reach the DUT and be sampled by the monitor
            repeat (2) @(posedge cfg.ID_vif.clk);

            phase.drop_objection(this);
        endtask
    endclass
endpackage
