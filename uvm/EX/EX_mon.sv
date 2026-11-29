package EX_monitor_pkg;
    import uvm_pkg::*;
    import EX_config_pkg::*;
    import EX_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class EX_monitor extends uvm_monitor;
        `uvm_component_utils(EX_monitor)

        virtual EX_if EX_vif;
        EX_config cfg;
        uvm_analysis_port #(EX_seq_item) mon_ap;

        function new(string name = "EX_monitor", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(EX_config)::get(this, "", "CFG", cfg))
                `uvm_fatal("build_phase", "EX MONITOR: Unable to get configuration")
            mon_ap = new("mon_ap", this);
            EX_vif = cfg.EX_vif;
        endfunction

        task run_phase(uvm_phase phase);
            EX_seq_item item;
            super.run_phase(phase);
            forever begin
                @(posedge EX_vif.clk);
                #1;
                item = EX_seq_item::type_id::create("item");
                // Stimulus snapshot
                item.rst_n           = EX_vif.rst_n;
                item.a_in            = EX_vif.a_in;
                item.b_in            = EX_vif.b_in;
                item.sign_ex         = EX_vif.sign_ex;
                item.aluout1         = EX_vif.aluout1;
                item.pc              = EX_vif.pc;
                item.rd_in           = EX_vif.rd_in;
                item.rs              = EX_vif.rs;
                item.rt              = EX_vif.rt;
                item.func            = EX_vif.func;
                item.alu_op          = EX_vif.alu_op;
                item.branch          = EX_vif.branch;
                item.jump            = EX_vif.jump;
                item.reg_write       = EX_vif.reg_write;
                item.mem_to          = EX_vif.mem_to;
                item.mem_read        = EX_vif.mem_read;
                item.mem_write       = EX_vif.mem_write;
                item.aluout_exmem    = EX_vif.aluout_exmem;
                item.writeback_memwb = EX_vif.writeback_memwb;
                item.rd_exmem        = EX_vif.rd_exmem;
                item.rd_memwb        = EX_vif.rd_memwb;
                item.regwrite_exmem  = EX_vif.regwrite_exmem;
                item.regwrite_memwb  = EX_vif.regwrite_memwb;
                // Combinational outputs
                item.aluout          = EX_vif.aluout;
                item.branch_taken    = EX_vif.branch_taken;
                item.pc_next         = EX_vif.pc_next;
                item.b_out           = EX_vif.b_out;
                item.rd_out          = EX_vif.rd_out;
                item.rs_out          = EX_vif.rs_out;
                item.rt_out          = EX_vif.rt_out;
                item.reg_write_comb  = EX_vif.reg_write_comb;
                item.mem_to_comb     = EX_vif.mem_to_comb;
                item.mem_read_comb   = EX_vif.mem_read_comb;
                item.mem_write_comb  = EX_vif.mem_write_comb;
                item.forward_a       = EX_vif.forward_a;
                item.forward_b       = EX_vif.forward_b;
                // Registered outputs (latched on this posedge)
                item.aluout_reg      = EX_vif.aluout_reg;
                item.b_reg           = EX_vif.b_reg;
                item.rd_reg          = EX_vif.rd_reg;
                item.reg_write_reg   = EX_vif.reg_write_reg;
                item.mem_read_reg    = EX_vif.mem_read_reg;
                item.mem_write_reg   = EX_vif.mem_write_reg;
                item.mem_to_reg      = EX_vif.mem_to_reg;
                mon_ap.write(item);
            end
        endtask
    endclass
endpackage
