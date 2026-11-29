# Pipelined MIPS CPU

A fully pipelined 5-stage MIPS CPU implemented in Verilog, verified with a complete UVM testbench suite.

## Architecture

The CPU implements the classic 5-stage MIPS pipeline:

| Stage | Description |
|-------|-------------|
| **IF**  | Instruction Fetch — PC register, instruction memory |
| **ID**  | Instruction Decode — register file, control unit, hazard detection |
| **EX**  | Execute — ALU, forwarding unit |
| **MEM** | Memory — data memory, GPIO/console output |
| **WB**  | Write-Back — result mux, register write |

### Key Features
- Full data forwarding (EX→EX, MEM→EX, WB→ID) via `forward_control.v`
- Hazard detection and pipeline stalling for load-use hazards (`hazard_detection.v`)
- Branch support (`beq`) with forwarded operand comparison
- Memory-mapped console output (`0x3FF`) and halt (`0x3FE`) visible from the testbench
- Pipeline registers: `IF/ID`, `ID/EX`, `EX/MEM`, `MEM/WB`

## Block Diagram & Synthesis

The top-level RTL (`cpu_top`) was analyzed and elaborated in **Quartus Prime Lite 25.1std** (Cyclone V `5CGXFC7C7F23C8`) with **0 errors**.

- **RTL Viewer Block Diagram:** [docs/mips_rtl_diagram.pdf](docs/mips_rtl_diagram.pdf)
- **Quartus Project:** [quartus/mips_cpu.qpf](quartus/mips_cpu.qpf) (or regenerate via `quartus_sh -t quartus/create_proj.tcl`)

## Repository Structure

```
.
├── design/          # RTL source (Verilog)
│   ├── cpu.v              # Top-level pipeline integration
│   ├── if.v               # Instruction Fetch stage
│   ├── decode.v           # Instruction Decode / register file
│   ├── execute.v          # ALU and execution stage
│   ├── mem_cpu.v          # Memory access stage
│   ├── write_back.v       # Write-Back stage
│   ├── forward_control.v  # Forwarding unit
│   ├── hazard_detection.v # Load-use hazard detection
│   ├── main_control.v     # Main control signals
│   ├── pc.v               # Program Counter
│   ├── if_id.v            # IF/ID pipeline register
│   ├── id_ex.v            # ID/EX pipeline register
│   ├── ex_mem.v           # EX/MEM pipeline register
│   ├── mem_wb.v           # MEM/WB pipeline register
│   └── ...
│
├── docs/            # Architecture & RTL diagrams
│   └── mips_rtl_diagram.pdf  # Quartus Prime RTL Viewer block diagram
│
├── quartus/         # Quartus Prime Lite project files
│   ├── mips_cpu.qpf
│   ├── mips_cpu.qsf
│   └── create_proj.tcl
│
└── uvm/             # UVM Verification Testbench (SystemVerilog)
    ├── wrappers/          # DUT wrapper modules (bind interfaces to RTL)
    │   ├── if_wrap.sv
    │   ├── id_wrap.sv
    │   ├── ex_wrap.sv
    │   ├── mem_wrap.sv
    │   ├── wb_wrap.sv
    │   └── mips_wrap.sv
    ├── IF/                # IF-stage UVM testbench
    ├── ID/                # ID-stage UVM testbench
    ├── EX/                # EX-stage UVM testbench
    ├── MEM/               # MEM-stage UVM testbench
    ├── WB/                # WB-stage UVM testbench
    └── MIPS/              # Full CPU UVM testbench
        └── mips_program.sv    # MIPS test programs (directed + hazard tests)
```

## UVM Testbench

Each stage has its own self-contained UVM environment:

- **Interface** (`*_if.sv`) — clocking blocks; driver drives on `negedge`, monitor samples on `posedge + #1`
- **Driver** (`*_driver.sv`) — drives stimulus from sequences
- **Monitor** (`*_mon.sv`) — captures DUT outputs into transactions
- **Scoreboard** (`*_scoreboard.sv`) — compares DUT outputs against a reference model
- **Coverage** (`*_coverage.sv`) — functional coverage groups
- **SVA** (`*_sva.sv`) — SystemVerilog Assertions bound to the DUT
- **Sequences** (`*_sequence.sv`) — directed and constrained-random test vectors
- **Top** (`*_top.sv`) — simulation top; compiles with `-cover bcesft` on RTL

### Full-CPU Tests (`uvm/MIPS/`)

The full MIPS testbench runs complete programs and checks:
- Register write-back values on every `wen_wb` cycle
- Console output on every cycle `console_valid` is high
- Pipeline halt detection

Test programs in `mips_program.sv` cover:
- Basic ALU operations
- Load-use hazard + forwarding (EX→EX, MEM→EX, WB→ID)
- `lw` followed immediately by `sw` of the same register
- `beq` after a hazard (forwarded branch operands)

## Simulation

Tested with **QuestaSim**. To compile and run the full MIPS testbench:

```bash
# Compile RTL with coverage
vlog -sv -cover bcesft design/*.v uvm/wrappers/mips_wrap.sv

# Compile UVM TB (no coverage on TB itself)
vlog -sv +incdir+$UVM_HOME/src $UVM_HOME/src/uvm_pkg.sv uvm/MIPS/*.sv

# Run
vsim -coverage mips_top -do "run -all; quit"
```

## Author

Adel Wael — Electronics and Communications Engineering, Capital University
