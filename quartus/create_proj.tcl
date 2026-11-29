package require ::quartus::project

project_new -overwrite mips_cpu

set_global_assignment -name FAMILY "Cyclone V"
set_global_assignment -name DEVICE 5CGXFC7C7F23C8
set_global_assignment -name TOP_LEVEL_ENTITY cpu_top
set_global_assignment -name PROJECT_OUTPUT_DIRECTORY output_files

set_global_assignment -name VERILOG_FILE ../design/cpu.v
set_global_assignment -name VERILOG_FILE ../design/pc.v
set_global_assignment -name VERILOG_FILE ../design/if.v
set_global_assignment -name VERILOG_FILE ../design/if_id.v
set_global_assignment -name VERILOG_FILE ../design/main_control.v
set_global_assignment -name VERILOG_FILE ../design/decode.v
set_global_assignment -name VERILOG_FILE ../design/id_ex.v
set_global_assignment -name VERILOG_FILE ../design/forward_control.v
set_global_assignment -name VERILOG_FILE ../design/execute.v
set_global_assignment -name VERILOG_FILE ../design/ex_mem.v
set_global_assignment -name VERILOG_FILE ../design/mem_cpu.v
set_global_assignment -name VERILOG_FILE ../design/mem_wb.v
set_global_assignment -name VERILOG_FILE ../design/write_back.v
set_global_assignment -name VERILOG_FILE ../design/hazard_detection.v

project_close
