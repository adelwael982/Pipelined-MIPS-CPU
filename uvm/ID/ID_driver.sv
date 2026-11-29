package ID_driver_pkg;
    import uvm_pkg::*;
    import ID_config_pkg::*;
    import ID_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class ID_driver extends uvm_driver #(ID_seq_item);
        `uvm_component_utils(ID_driver)

        virtual ID_if ID_vif;
        ID_config cfg;

        function new(string name = "ID_driver", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(ID_config)::get(this, "", "CFG", cfg))
                `uvm_fatal("build_phase", "ID DRIVER: Unable to get configuration")
            ID_vif = cfg.ID_vif;
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            // Safe idle state
            ID_vif.rst_n        = 1;
            ID_vif.ir           = 0;
            ID_vif.pc           = 0;
            ID_vif.write_back   = 0;
            ID_vif.wen          = 0;
            ID_vif.waddr        = 0;
            ID_vif.stall        = 0;
            ID_vif.branch_taken = 0;
            forever begin
                seq_item_port.get_next_item(req);
                @(negedge ID_vif.clk);
                ID_vif.rst_n        = req.rst_n;
                ID_vif.ir           = req.ir;
                ID_vif.pc           = req.pc;
                ID_vif.write_back   = req.write_back;
                ID_vif.wen          = req.wen;
                ID_vif.waddr        = req.waddr;
                ID_vif.stall        = req.stall;
                ID_vif.branch_taken = req.branch_taken;
                seq_item_port.item_done();
            end
        endtask
    endclass
endpackage
