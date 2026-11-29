package IF_driver_pkg;
    import uvm_pkg::*;
    import IF_config_pkg::*;
    import IF_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class IF_driver extends uvm_driver #(IF_seq_item);
        `uvm_component_utils(IF_driver)

        virtual IF_if IF_vif;
        IF_config cfg;

        function new(string name = "IF_driver", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(IF_config)::get(this, "", "CFG", cfg))
                `uvm_fatal("build_phase", "IF DRIVER: Unable to get configuration")
            // TODO: obtain virtual interface from cfg.
            IF_vif=cfg.IF_vif;
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            forever begin
                seq_item_port.get_next_item(req);
                @(negedge IF_vif.clk);
                IF_vif.pc_in = req.pc_in;
                IF_vif.wdata = req.wdata;
                IF_vif.we    = req.we;
                seq_item_port.item_done();
            end
        endtask
    endclass
endpackage
