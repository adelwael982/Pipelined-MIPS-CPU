package MIPS_env_pkg;
    import uvm_pkg::*;
    import MIPS_agent_pkg::*;
    import MIPS_scoreboard_pkg::*;
    import MIPS_coverage_pkg::*;
    `include "uvm_macros.svh"

    class MIPS_env extends uvm_env;
        `uvm_component_utils(MIPS_env)

        MIPS_agent      agt;
        MIPS_scoreboard sb;
        MIPS_coverage   cov;

        function new(string name = "MIPS_env", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            agt = MIPS_agent::type_id::create("agt", this);
            sb  = MIPS_scoreboard::type_id::create("sb", this);
            cov = MIPS_coverage::type_id::create("cov", this);
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            agt.agt_ap.connect(sb.sb_export);
            agt.agt_ap.connect(cov.cov_export);
        endfunction
    endclass
endpackage
