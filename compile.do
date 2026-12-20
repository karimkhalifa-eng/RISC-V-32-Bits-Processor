#============================================================
# Questa / ModelSim Simulation Build Script (Phase 4)
#============================================================

# Create and map simulation library
if {![file exists work]} {
    vlib work
}
vmap work work

# Compile Phase 1 design modules
vlog -sv src/pc.sv
vlog -sv src/alu.sv
vlog -sv src/register_file.sv
vlog -sv src/inst_mem.sv
vlog -sv src/data_mem.sv
vlog -sv src/control_unit.sv

# Compile Phase 3 pipeline registers
vlog -sv src/if_id_reg.sv
vlog -sv src/id_ex.sv
vlog -sv src/ex_mem_reg.sv
vlog -sv src/mem_wb_reg.sv

# Compile Phase 4 forwarding unit and top module
vlog -sv src/forwarding_unit.sv
vlog -sv src/top_module.sv

# Compile Phase 1 testbenches
vlog -sv tb/pc_tb.sv
vlog -sv tb/alu_tb.sv
vlog -sv tb/register_file_tb.sv
vlog -sv tb/inst_mem_tb.sv
vlog -sv tb/data_mem_tb.sv
vlog -sv tb/control_unit_tb.sv

# Compile Phase 3 pipeline register testbenches
vlog -sv tb/if_id_reg_tb.sv
vlog -sv tb/id_ex_tb.sv
vlog -sv tb/ex_mem_reg_tb.sv
vlog -sv tb/mem_wb_reg_tb.sv

# Compile Phase 4 forwarding unit and top-level testbenches
vlog -sv tb/forwarding_unit_tb.sv
vlog -sv tb/top_module_tb.sv