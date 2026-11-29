package WB_driver_pkg;
    import uvm_pkg::*;
    import WB_config_pkg::*;
    import WB_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class WB_driver extends uvm_driver #(WB_seq_item);
        `uvm_component_utils(WB_driver)

        virtual WB_if WB_vif;
        WB_config cfg;

        function new(string name = "WB_driver", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(WB_config)::get(this, "", "CFG", cfg))
                `uvm_fatal("build_phase", "WB DRIVER: Unable to get configuration")
            WB_vif = cfg.WB_vif;
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            // Safe idle state
            WB_vif.rst_n         = 1;
            WB_vif.rd_in         = 0;
            WB_vif.reg_write     = 0;
            WB_vif.mem_to        = 0;
            WB_vif.aluout_in     = 0;
            WB_vif.mdr_in        = 0;
            WB_vif.mem_read_idex = 0;
            WB_vif.rd_idex       = 0;
            WB_vif.rs_ifid       = 0;
            WB_vif.rt_ifid       = 0;
            forever begin
                seq_item_port.get_next_item(req);
                @(negedge WB_vif.clk);
                WB_vif.rst_n         = req.rst_n;
                WB_vif.rd_in         = req.rd_in;
                WB_vif.reg_write     = req.reg_write;
                WB_vif.mem_to        = req.mem_to;
                WB_vif.aluout_in     = req.aluout_in;
                WB_vif.mdr_in        = req.mdr_in;
                WB_vif.mem_read_idex = req.mem_read_idex;
                WB_vif.rd_idex       = req.rd_idex;
                WB_vif.rs_ifid       = req.rs_ifid;
                WB_vif.rt_ifid       = req.rt_ifid;
                seq_item_port.item_done();
            end
        endtask
    endclass
endpackage
