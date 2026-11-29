package MIPS_driver_pkg;
    import uvm_pkg::*;
    import MIPS_config_pkg::*;
    import MIPS_seq_item_pkg::*;
    `include "uvm_macros.svh"

    class MIPS_driver extends uvm_driver #(MIPS_seq_item);
        `uvm_component_utils(MIPS_driver)

        virtual MIPS_if MIPS_vif;
        MIPS_config     cfg;
        MIPS_seq_item   stim_seq_item;

        function new(string name = "MIPS_driver", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(MIPS_config)::get(this, "", "CFG", cfg))
                `uvm_fatal("build_phase", "MIPS DRIVER: Unable to get configuration")
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            MIPS_vif = cfg.MIPS_vif;
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            MIPS_vif.rst_n = 1'b0;

            forever begin
                stim_seq_item = MIPS_seq_item::type_id::create("stim_seq_item");
                seq_item_port.get_next_item(stim_seq_item);

                @(negedge MIPS_vif.clk);
                MIPS_vif.rst_n <= stim_seq_item.rst_n;

                seq_item_port.item_done();
            end
        endtask
    endclass
endpackage
