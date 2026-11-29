package MIPS_agent_pkg;
    import uvm_pkg::*;
    import MIPS_config_pkg::*;
    import MIPS_seq_item_pkg::*;
    import MIPS_sequencer_pkg::*;
    import MIPS_driver_pkg::*;
    import MIPS_monitor_pkg::*;
    `include "uvm_macros.svh"

    class MIPS_agent extends uvm_agent;
        `uvm_component_utils(MIPS_agent)

        MIPS_sequencer sqr;
        MIPS_driver    drv;
        MIPS_monitor   mon;
        MIPS_config    cfg;
        uvm_analysis_port #(MIPS_seq_item) agt_ap;

        function new(string name = "MIPS_agent", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(MIPS_config)::get(this, "", "CFG", cfg))
                `uvm_fatal("build_phase", "MIPS AGENT: Unable to get configuration")

            mon = MIPS_monitor::type_id::create("mon", this);
            if (get_is_active() == UVM_ACTIVE) begin
                sqr = MIPS_sequencer::type_id::create("sqr", this);
                drv = MIPS_driver::type_id::create("drv", this);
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
