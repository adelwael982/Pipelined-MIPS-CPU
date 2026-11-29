package MEM_driver_pkg;
    import uvm_pkg::*;
    import MEM_config_pkg::*;
    import MEM_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class MEM_driver extends uvm_driver #(MEM_seq_item);
        `uvm_component_utils(MEM_driver)

        virtual MEM_if MEM_vif;
        MEM_config cfg;

        function new(string name = "MEM_driver", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(MEM_config)::get(this, "", "CFG", cfg))
                `uvm_fatal("build_phase", "MEM DRIVER: Unable to get configuration")
            MEM_vif = cfg.MEM_vif;
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            // Safe idle state
            MEM_vif.rst_n     = 1;
            MEM_vif.aluout_in = 0;
            MEM_vif.b_in      = 0;
            MEM_vif.rd_in     = 0;
            MEM_vif.reg_write = 0;
            MEM_vif.mem_to    = 0;
            MEM_vif.mem_read  = 0;
            MEM_vif.mem_write = 0;
            forever begin
                seq_item_port.get_next_item(req);
                @(negedge MEM_vif.clk);
                MEM_vif.rst_n     = req.rst_n;
                MEM_vif.aluout_in = req.aluout_in;
                MEM_vif.b_in      = req.b_in;
                MEM_vif.rd_in     = req.rd_in;
                MEM_vif.reg_write = req.reg_write;
                MEM_vif.mem_to    = req.mem_to;
                MEM_vif.mem_read  = req.mem_read;
                MEM_vif.mem_write = req.mem_write;
                seq_item_port.item_done();
            end
        endtask
    endclass
endpackage
