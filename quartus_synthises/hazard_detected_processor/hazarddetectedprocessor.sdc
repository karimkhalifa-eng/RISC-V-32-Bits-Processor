#============================================================
# Clock Constraint (adjust -period to your target clock in ns)
# Example: 20.0 ns = 50 MHz (use 10.0 ns for 100 MHz, etc.)
#============================================================
create_clock -name {clk} -period 25.000 -waveform { 0.000 10.000 } [get_ports {clk}]

#============================================================
# Clock Uncertainty & Derived Clocks
#============================================================
derive_clock_uncertainty

#============================================================
# Asynchronous Active-Low Reset (false path for recovery/removal)
#============================================================
set_false_path -from [get_ports {reset}]

#============================================================
# Top-Level Output Delays (relative to clk)
# Adjust delay values (in ns) if targeting a specific board/pinout
#============================================================
set_output_delay -clock [get_clocks {clk}] -max 2.000 [get_ports {debug_pc[*] debug_instruction[*] debug_alu_result[*]}]
set_output_delay -clock [get_clocks {clk}] -min -0.500 [get_ports {debug_pc[*] debug_instruction[*] debug_alu_result[*]}]