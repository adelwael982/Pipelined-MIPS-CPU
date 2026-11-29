package ID_env_pkg;
    import uvm_pkg::*;
    import ID_agent_pkg::*;
    import ID_scoreboard_pkg::*;
    import ID_coverage_pkg::*;
    `include "uvm_macros.svh"

    class ID_env extends uvm_env;
        `uvm_component_utils(ID_env)

        ID_agent      agt;
        ID_scoreboard sb;
        ID_coverage   cov;

        function new(string name = "ID_env", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            agt = ID_agent::type_id::create("agt", this);
            sb  = ID_scoreboard::type_id::create("sb", this);
            cov = ID_coverage::type_id::create("cov", this);
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            agt.agt_ap.connect(sb.sb_export);
            agt.agt_ap.connect(cov.cov_export);
        endfunction
    endclass
endpackage
