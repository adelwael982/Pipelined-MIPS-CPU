package IF_agent_pkg;
    import uvm_pkg::*;
    import IF_config_pkg::*;
    import IF_seq_item_pkg::*;
    import IF_sequencer_pkg::*;
    import IF_driver_pkg::*;
    import IF_monitor_pkg::*;
    `include "uvm_macros.svh"

    class IF_agent extends uvm_agent;
        `uvm_component_utils(IF_agent)

        IF_sequencer sqr;
        IF_driver    drv;
        IF_monitor   mon;
        IF_config    cfg;
        uvm_analysis_port #(IF_seq_item) agt_ap;

        function new(string name = "IF_agent", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(IF_config)::get(this, "", "CFG", cfg))
                `uvm_fatal("build_phase", "IF AGENT: Unable to get configuration")

            mon = IF_monitor::type_id::create("mon", this);
            if (get_is_active() == UVM_ACTIVE) begin
                sqr = IF_sequencer::type_id::create("sqr", this);
                drv = IF_driver::type_id::create("drv", this);
            end
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            if (get_is_active() == UVM_ACTIVE)
                drv.seq_item_port.connect(sqr.seq_item_export);
            agt_ap = mon.mon_ap;
        endfunction
    endclass
endpackage
