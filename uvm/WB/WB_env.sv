package WB_env_pkg;
    import uvm_pkg::*;
    import WB_agent_pkg::*;
    import WB_scoreboard_pkg::*;
    import WB_coverage_pkg::*;
    `include "uvm_macros.svh"

    class WB_env extends uvm_env;
        `uvm_component_utils(WB_env)

        WB_agent      agt;
        WB_scoreboard sb;
        WB_coverage   cov;

        function new(string name = "WB_env", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            agt = WB_agent::type_id::create("agt", this);
            sb  = WB_scoreboard::type_id::create("sb", this);
            cov = WB_coverage::type_id::create("cov", this);
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            agt.agt_ap.connect(sb.sb_export);
            agt.agt_ap.connect(cov.cov_export);
        endfunction
    endclass
endpackage
