package WB_agent_pkg;
    import uvm_pkg::*;
    import WB_config_pkg::*;
    import WB_seq_item_pkg::*;
    import WB_sequencer_pkg::*;
    import WB_driver_pkg::*;
    import WB_monitor_pkg::*;
    `include "uvm_macros.svh"

    class WB_agent extends uvm_agent;
        `uvm_component_utils(WB_agent)

        WB_sequencer sqr;
        WB_driver    drv;
        WB_monitor   mon;
        WB_config    cfg;
        uvm_analysis_port #(WB_seq_item) agt_ap;

        function new(string name = "WB_agent", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(WB_config)::get(this, "", "CFG", cfg))
                `uvm_fatal("build_phase", "WB AGENT: Unable to get configuration")

            mon = WB_monitor::type_id::create("mon", this);
            if (get_is_active() == UVM_ACTIVE) begin
                sqr = WB_sequencer::type_id::create("sqr", this);
                drv = WB_driver::type_id::create("drv", this);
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
