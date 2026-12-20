# 1. Create the main clock (example: 10 ns period -> 100 MHz, matching 5 ns half-period in TB)
create_clock -name clk -period 12.000 [get_ports {clk}]

# 2. Account for PLL/clock jitter and routing uncertainty
derive_clock_uncertainty

# 3. Optional: cut timing paths on active-low reset if asynchronous
set_false_path -from [get_ports {reset}]