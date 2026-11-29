package IF_monitor_pkg;
    import uvm_pkg::*;
    import IF_config_pkg::*;
    import IF_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class IF_monitor extends uvm_monitor;
        `uvm_component_utils(IF_monitor)

        virtual IF_if IF_vif;
        IF_config cfg;
        uvm_analysis_port #(IF_seq_item) mon_ap;

        function new(string name = "IF_monitor", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(IF_config)::get(this, "", "CFG", cfg))
                `uvm_fatal("build_phase", "IF MONITOR: Unable to get configuration")
            mon_ap = new("mon_ap", this);
            IF_vif = cfg.IF_vif;
        endfunction

        task run_phase(uvm_phase phase);
            IF_seq_item item;
            super.run_phase(phase);
            forever begin
                @(posedge IF_vif.clk);
                #1;
                item = IF_seq_item::type_id::create("item");
                item.we        = IF_vif.we;
                item.wdata     = IF_vif.wdata;
                item.pc_in     = IF_vif.pc_in;
                item.ir        = IF_vif.ir;
                item.pc_plus_4 = IF_vif.pc_plus_4;
                mon_ap.write(item);
            end
        endtask
    endclass
endpackage
