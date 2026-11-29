package MEM_agent_pkg;
    import uvm_pkg::*;
    import MEM_config_pkg::*;
    import MEM_seq_item_pkg::*;
    import MEM_sequencer_pkg::*;
    import MEM_driver_pkg::*;
    import MEM_monitor_pkg::*;
    `include "uvm_macros.svh"

    class MEM_agent extends uvm_agent;
        `uvm_component_utils(MEM_agent)

        MEM_sequencer sqr;
        MEM_driver    drv;
        MEM_monitor   mon;
        MEM_config    cfg;
        uvm_analysis_port #(MEM_seq_item) agt_ap;

        function new(string name = "MEM_agent", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(MEM_config)::get(this, "", "CFG", cfg))
                `uvm_fatal("build_phase", "MEM AGENT: Unable to get configuration")

            mon = MEM_monitor::type_id::create("mon", this);
            if (get_is_active() == UVM_ACTIVE) begin
                sqr = MEM_sequencer::type_id::create("sqr", this);
                drv = MEM_driver::type_id::create("drv", this);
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
