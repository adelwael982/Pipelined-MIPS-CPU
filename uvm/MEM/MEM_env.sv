package MEM_env_pkg;
    import uvm_pkg::*;
    import MEM_agent_pkg::*;
    import MEM_scoreboard_pkg::*;
    import MEM_coverage_pkg::*;
    `include "uvm_macros.svh"

    class MEM_env extends uvm_env;
        `uvm_component_utils(MEM_env)

        MEM_agent      agt;
        MEM_scoreboard sb;
        MEM_coverage   cov;

        function new(string name = "MEM_env", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            agt = MEM_agent::type_id::create("agt", this);
            sb  = MEM_scoreboard::type_id::create("sb", this);
            cov = MEM_coverage::type_id::create("cov", this);
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            agt.agt_ap.connect(sb.sb_export);
            agt.agt_ap.connect(cov.cov_export);
        endfunction
    endclass
endpackage
