package IF_test_pkg;
    import uvm_pkg::*;
    import IF_config_pkg::*;
    import IF_env_pkg::*;
    import IF_sequences_pkg::*;
    `include "uvm_macros.svh"

    class IF_test extends uvm_test;
        `uvm_component_utils(IF_test)

        IF_env    env;
        IF_config cfg;

        IF_directed_seq    directed_seq;
        IF_random_seq_both random_seq_both;
        IF_random_seq_op   random_seq_op;
        IF_random_seq_func random_seq_func;

        function new(string name = "IF_test", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);

            cfg = IF_config::type_id::create("cfg");
            if (!uvm_config_db#(virtual IF_if)::get(this, "", "IF_IF", cfg.IF_vif))
                `uvm_fatal("build_phase", "TEST: Unable to get the virtual interface IF_IF")
            uvm_config_db#(IF_config)::set(this, "*", "CFG", cfg);

            env             = IF_env::type_id::create("env", this);
            directed_seq    = IF_directed_seq::type_id::create("directed_seq");
            random_seq_both = IF_random_seq_both::type_id::create("random_seq_both");
            random_seq_op   = IF_random_seq_op::type_id::create("random_seq_op");
            random_seq_func = IF_random_seq_func::type_id::create("random_seq_func");
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            phase.raise_objection(this);
            `uvm_info("TEST", "Directed sequence", UVM_MEDIUM)
            directed_seq.start(env.agt.sqr);

            `uvm_info("TEST", "Random sequence (both opcode & funct unconstrained)", UVM_MEDIUM)
            random_seq_both.start(env.agt.sqr);

            `uvm_info("TEST", "Random sequence (opcode unconstrained)", UVM_MEDIUM)
            random_seq_op.start(env.agt.sqr);

            `uvm_info("TEST", "Random sequence (funct unconstrained)", UVM_MEDIUM)
            random_seq_func.start(env.agt.sqr);

            // let the last item reach the DUT and be sampled by the monitor
            repeat (2) @(posedge cfg.IF_vif.clk);

            phase.drop_objection(this);
        endtask
    endclass
endpackage
