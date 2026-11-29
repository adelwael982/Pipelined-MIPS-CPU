package EX_driver_pkg;
    import uvm_pkg::*;
    import EX_config_pkg::*;
    import EX_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class EX_driver extends uvm_driver #(EX_seq_item);
        `uvm_component_utils(EX_driver)

        virtual EX_if EX_vif;
        EX_config cfg;

        function new(string name = "EX_driver", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(EX_config)::get(this, "", "CFG", cfg))
                `uvm_fatal("build_phase", "EX DRIVER: Unable to get configuration")
            EX_vif = cfg.EX_vif;
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            // Safe idle state
            EX_vif.rst_n           = 1;
            EX_vif.a_in            = 0;
            EX_vif.b_in            = 0;
            EX_vif.sign_ex         = 0;
            EX_vif.aluout1         = 0;
            EX_vif.pc              = 0;
            EX_vif.rd_in           = 0;
            EX_vif.rs              = 0;
            EX_vif.rt              = 0;
            EX_vif.func            = 0;
            EX_vif.alu_op          = 0;
            EX_vif.branch          = 0;
            EX_vif.jump            = 0;
            EX_vif.reg_write       = 0;
            EX_vif.mem_to          = 0;
            EX_vif.mem_read        = 0;
            EX_vif.mem_write       = 0;
            EX_vif.aluout_exmem    = 0;
            EX_vif.writeback_memwb = 0;
            EX_vif.rd_exmem        = 0;
            EX_vif.rd_memwb        = 0;
            EX_vif.regwrite_exmem  = 0;
            EX_vif.regwrite_memwb  = 0;
            forever begin
                seq_item_port.get_next_item(req);
                @(negedge EX_vif.clk);
                EX_vif.rst_n           = req.rst_n;
                EX_vif.a_in            = req.a_in;
                EX_vif.b_in            = req.b_in;
                EX_vif.sign_ex         = req.sign_ex;
                EX_vif.aluout1         = req.aluout1;
                EX_vif.pc              = req.pc;
                EX_vif.rd_in           = req.rd_in;
                EX_vif.rs              = req.rs;
                EX_vif.rt              = req.rt;
                EX_vif.func            = req.func;
                EX_vif.alu_op          = req.alu_op;
                EX_vif.branch          = req.branch;
                EX_vif.jump            = req.jump;
                EX_vif.reg_write       = req.reg_write;
                EX_vif.mem_to          = req.mem_to;
                EX_vif.mem_read        = req.mem_read;
                EX_vif.mem_write       = req.mem_write;
                EX_vif.aluout_exmem    = req.aluout_exmem;
                EX_vif.writeback_memwb = req.writeback_memwb;
                EX_vif.rd_exmem        = req.rd_exmem;
                EX_vif.rd_memwb        = req.rd_memwb;
                EX_vif.regwrite_exmem  = req.regwrite_exmem;
                EX_vif.regwrite_memwb  = req.regwrite_memwb;
                seq_item_port.item_done();
            end
        endtask
    endclass
endpackage
