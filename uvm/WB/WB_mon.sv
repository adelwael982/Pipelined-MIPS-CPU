package WB_monitor_pkg;
    import uvm_pkg::*;
    import WB_config_pkg::*;
    import WB_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class WB_monitor extends uvm_monitor;
        `uvm_component_utils(WB_monitor)

        virtual WB_if WB_vif;
        WB_config cfg;
        uvm_analysis_port #(WB_seq_item) mon_ap;

        function new(string name = "WB_monitor", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(WB_config)::get(this, "", "CFG", cfg))
                `uvm_fatal("build_phase", "WB MONITOR: Unable to get configuration")
            mon_ap = new("mon_ap", this);
            WB_vif = cfg.WB_vif;
        endfunction

        task run_phase(uvm_phase phase);
            WB_seq_item item;
            super.run_phase(phase);
            forever begin
                @(posedge WB_vif.clk);
                #1;
                item = WB_seq_item::type_id::create("item");
                // Stimulus snapshot
                item.rst_n         = WB_vif.rst_n;
                item.rd_in         = WB_vif.rd_in;
                item.reg_write     = WB_vif.reg_write;
                item.mem_to        = WB_vif.mem_to;
                item.aluout_in     = WB_vif.aluout_in;
                item.mdr_in        = WB_vif.mdr_in;
                item.mem_read_idex = WB_vif.mem_read_idex;
                item.rd_idex       = WB_vif.rd_idex;
                item.rs_ifid       = WB_vif.rs_ifid;
                item.rt_ifid       = WB_vif.rt_ifid;
                // Registered mem_wb outputs
                item.rd_reg        = WB_vif.rd_reg;
                item.reg_write_reg = WB_vif.reg_write_reg;
                item.mem_to_reg    = WB_vif.mem_to_reg;
                item.aluout_reg    = WB_vif.aluout_reg;
                item.mdr_reg       = WB_vif.mdr_reg;
                // Combinational write_back and hazard_detection outputs
                item.wen           = WB_vif.wen;
                item.writeback     = WB_vif.writeback;
                item.rd_addr       = WB_vif.rd_addr;
                item.stall         = WB_vif.stall;
                mon_ap.write(item);
            end
        endtask
    endclass
endpackage
