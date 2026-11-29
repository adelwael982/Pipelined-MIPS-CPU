package ID_monitor_pkg;
    import uvm_pkg::*;
    import ID_config_pkg::*;
    import ID_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class ID_monitor extends uvm_monitor;
        `uvm_component_utils(ID_monitor)

        virtual ID_if ID_vif;
        ID_config cfg;
        uvm_analysis_port #(ID_seq_item) mon_ap;

        function new(string name = "ID_monitor", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(ID_config)::get(this, "", "CFG", cfg))
                `uvm_fatal("build_phase", "ID MONITOR: Unable to get configuration")
            mon_ap = new("mon_ap", this);
            ID_vif = cfg.ID_vif;
        endfunction

        task run_phase(uvm_phase phase);
            ID_seq_item item;
            super.run_phase(phase);
            forever begin
                @(posedge ID_vif.clk);
                #1;
                item = ID_seq_item::type_id::create("item");
                // Stimulus snapshot
                item.rst_n        = ID_vif.rst_n;
                item.ir           = ID_vif.ir;
                item.pc           = ID_vif.pc;
                item.write_back   = ID_vif.write_back;
                item.wen          = ID_vif.wen;
                item.waddr        = ID_vif.waddr;
                item.stall        = ID_vif.stall;
                item.branch_taken = ID_vif.branch_taken;
                // Combinational outputs
                item.rs_out       = ID_vif.rs_out;
                item.rt_out       = ID_vif.rt_out;
                item.rd_out       = ID_vif.rd_out;
                item.func         = ID_vif.func;
                item.offset_out   = ID_vif.offset_out;
                item.a_out        = ID_vif.a_out;
                item.b_out        = ID_vif.b_out;
                item.sign_ex      = ID_vif.sign_ex;
                item.aluout1      = ID_vif.aluout1;
                item.branch_comb  = ID_vif.branch_comb;
                item.jump_comb    = ID_vif.jump_comb;
                item.reg_wire_comb= ID_vif.reg_wire_comb;
                item.mem_to_comb  = ID_vif.mem_to_comb;
                item.mem_read_comb= ID_vif.mem_read_comb;
                item.alu_src_comb = ID_vif.alu_src_comb;
                item.mem_write_comb=ID_vif.mem_write_comb;
                item.alu_op_comb  = ID_vif.alu_op_comb;
                // Registered outputs (latched previous cycle)
                item.a_reg        = ID_vif.a_reg;
                item.b_reg        = ID_vif.b_reg;
                item.sign_ex_reg  = ID_vif.sign_ex_reg;
                item.aluout1_reg  = ID_vif.aluout1_reg;
                item.pc_reg       = ID_vif.pc_reg;
                item.rd_reg       = ID_vif.rd_reg;
                item.rs_reg       = ID_vif.rs_reg;
                item.rt_reg       = ID_vif.rt_reg;
                item.func_reg     = ID_vif.func_reg;
                item.reg_write_reg= ID_vif.reg_write_reg;
                item.mem_read_reg = ID_vif.mem_read_reg;
                item.mem_write_reg= ID_vif.mem_write_reg;
                item.mem_to_reg   = ID_vif.mem_to_reg;
                item.alu_src_reg  = ID_vif.alu_src_reg;
                item.branch_reg   = ID_vif.branch_reg;
                item.jump_reg     = ID_vif.jump_reg;
                item.alu_op_reg   = ID_vif.alu_op_reg;
                mon_ap.write(item);
            end
        endtask
    endclass
endpackage
