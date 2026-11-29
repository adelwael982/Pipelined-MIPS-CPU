package MEM_monitor_pkg;
    import uvm_pkg::*;
    import MEM_config_pkg::*;
    import MEM_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class MEM_monitor extends uvm_monitor;
        `uvm_component_utils(MEM_monitor)

        virtual MEM_if MEM_vif;
        MEM_config cfg;
        uvm_analysis_port #(MEM_seq_item) mon_ap;

        function new(string name = "MEM_monitor", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(MEM_config)::get(this, "", "CFG", cfg))
                `uvm_fatal("build_phase", "MEM MONITOR: Unable to get configuration")
            mon_ap = new("mon_ap", this);
            MEM_vif = cfg.MEM_vif;
        endfunction

        task run_phase(uvm_phase phase);
            MEM_seq_item item;
            super.run_phase(phase);
            forever begin
                @(posedge MEM_vif.clk);
                #1;
                item = MEM_seq_item::type_id::create("item");
                // Stimulus snapshot
                item.rst_n          = MEM_vif.rst_n;
                item.aluout_in      = MEM_vif.aluout_in;
                item.b_in           = MEM_vif.b_in;
                item.rd_in          = MEM_vif.rd_in;
                item.reg_write      = MEM_vif.reg_write;
                item.mem_to         = MEM_vif.mem_to;
                item.mem_read       = MEM_vif.mem_read;
                item.mem_write      = MEM_vif.mem_write;
                // Combinational and memory-mapped outputs
                item.aluout_out     = MEM_vif.aluout_out;
                item.mdr            = MEM_vif.mdr;
                item.rd_out         = MEM_vif.rd_out;
                item.reg_write_comb = MEM_vif.reg_write_comb;
                item.mem_to_comb    = MEM_vif.mem_to_comb;
                item.console_out    = MEM_vif.console_out;
                item.console_valid  = MEM_vif.console_valid;
                item.halt           = MEM_vif.halt;
                // Registered outputs (latched on this posedge)
                item.aluout_reg     = MEM_vif.aluout_reg;
                item.mdr_reg        = MEM_vif.mdr_reg;
                item.rd_reg         = MEM_vif.rd_reg;
                item.reg_write_reg  = MEM_vif.reg_write_reg;
                item.mem_to_reg     = MEM_vif.mem_to_reg;
                mon_ap.write(item);
            end
        endtask
    endclass
endpackage
