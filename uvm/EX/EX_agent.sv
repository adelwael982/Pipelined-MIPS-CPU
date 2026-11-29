package EX_agent_pkg;
    import uvm_pkg::*;
    import EX_config_pkg::*;
    import EX_seq_item_pkg::*;
    import EX_sequencer_pkg::*;
    import EX_driver_pkg::*;
    import EX_monitor_pkg::*;
    `include "uvm_macros.svh"

    class EX_agent extends uvm_agent;
        `uvm_component_utils(EX_agent)

        EX_sequencer sqr;
        EX_driver    drv;
        EX_monitor   mon;
        EX_config    cfg;
        uvm_analysis_port #(EX_seq_item) agt_ap;

        function new(string name = "EX_agent", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(EX_config)::get(this, "", "CFG", cfg))
                `uvm_fatal("build_phase", "EX AGENT: Unable to get configuration")

            mon = EX_monitor::type_id::create("mon", this);
            if (get_is_active() == UVM_ACTIVE) begin
                sqr = EX_sequencer::type_id::create("sqr", this);
                drv = EX_driver::type_id::create("drv", this);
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
