package IF_env_pkg;
    import uvm_pkg::*;
    import IF_agent_pkg::*;
    import IF_scoreboard_pkg::*;
    import IF_coverage_pkg::*;
    `include "uvm_macros.svh"

    class IF_env extends uvm_env;
        `uvm_component_utils(IF_env)

        IF_agent      agt;
        IF_scoreboard sb;
        IF_coverage   cov;

        function new(string name = "IF_env", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            agt = IF_agent::type_id::create("agt", this);
            sb  = IF_scoreboard::type_id::create("sb", this);
            cov = IF_coverage::type_id::create("cov", this);
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            agt.agt_ap.connect(sb.sb_export);
            agt.agt_ap.connect(cov.cov_export);
        endfunction
    endclass
endpackage
