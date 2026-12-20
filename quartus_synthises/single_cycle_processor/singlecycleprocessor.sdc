

# ============================================================
# Timing Constraints
# Target clock frequency = 50 MHz
# Clock period = 20 ns
# ============================================================

create_clock -name clk -period 20.000 [get_ports {clk}]

# Derive clock uncertainty
derive_clock_uncertainty
