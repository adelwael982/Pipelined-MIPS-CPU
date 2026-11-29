package EX_env_pkg;
    import uvm_pkg::*;
    import EX_agent_pkg::*;
    import EX_scoreboard_pkg::*;
    import EX_coverage_pkg::*;
    `include "uvm_macros.svh"

    class EX_env extends uvm_env;
        `uvm_component_utils(EX_env)

        EX_agent      agt;
        EX_scoreboard sb;
        EX_coverage   cov;

        function new(string name = "EX_env", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            agt = EX_agent::type_id::create("agt", this);
            sb  = EX_scoreboard::type_id::create("sb", this);
            cov = EX_coverage::type_id::create("cov", this);
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            agt.agt_ap.connect(sb.sb_export);
            agt.agt_ap.connect(cov.cov_export);
        endfunction
    endclass
endpackage
