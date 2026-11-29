package MIPS_monitor_pkg;
    import uvm_pkg::*;
    import MIPS_config_pkg::*;
    import MIPS_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class MIPS_monitor extends uvm_monitor;
        `uvm_component_utils(MIPS_monitor)

        virtual MIPS_if MIPS_vif;
        MIPS_config     cfg;
        MIPS_seq_item   rsp_seq_item;
        uvm_analysis_port #(MIPS_seq_item) mon_ap;

        function new(string name = "MIPS_monitor", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(MIPS_config)::get(this, "", "CFG", cfg))
                `uvm_fatal("build_phase", "MIPS MONITOR: Unable to get configuration")
            mon_ap = new("mon_ap", this);
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            MIPS_vif = cfg.MIPS_vif;
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            forever begin
                @(posedge MIPS_vif.clk);
                #1;
                rsp_seq_item = MIPS_seq_item::type_id::create("rsp_seq_item");
                rsp_seq_item.rst_n         = MIPS_vif.rst_n;
                rsp_seq_item.console_out   = MIPS_vif.console_out;
                rsp_seq_item.console_valid = MIPS_vif.console_valid;
                rsp_seq_item.halt          = MIPS_vif.halt;
                rsp_seq_item.pc            = MIPS_vif.pc;
                rsp_seq_item.ir_if         = MIPS_vif.ir_if;
                rsp_seq_item.ir_id         = MIPS_vif.ir_id;
                rsp_seq_item.stall         = MIPS_vif.stall;
                rsp_seq_item.branch_taken  = MIPS_vif.branch_taken;
                rsp_seq_item.forward_a     = MIPS_vif.forward_a;
                rsp_seq_item.forward_b     = MIPS_vif.forward_b;
                rsp_seq_item.wen_wb        = MIPS_vif.wen_wb;
                rsp_seq_item.writeback_wb  = MIPS_vif.writeback_wb;
                rsp_seq_item.rd_addr_wb    = MIPS_vif.rd_addr_wb;
                mon_ap.write(rsp_seq_item);
            end
        endtask
    endclass
endpackage
