package ID_agent_pkg;
    import uvm_pkg::*;
    import ID_config_pkg::*;
    import ID_seq_item_pkg::*;
    import ID_sequencer_pkg::*;
    import ID_driver_pkg::*;
    import ID_monitor_pkg::*;
    `include "uvm_macros.svh"

    class ID_agent extends uvm_agent;
        `uvm_component_utils(ID_agent)

        ID_sequencer sqr;
        ID_driver    drv;
        ID_monitor   mon;
        ID_config    cfg;
        uvm_analysis_port #(ID_seq_item) agt_ap;

        function new(string name = "ID_agent", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(ID_config)::get(this, "", "CFG", cfg))
                `uvm_fatal("build_phase", "ID AGENT: Unable to get configuration")

            mon = ID_monitor::type_id::create("mon", this);
            if (get_is_active() == UVM_ACTIVE) begin
                sqr = ID_sequencer::type_id::create("sqr", this);
                drv = ID_driver::type_id::create("drv", this);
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
