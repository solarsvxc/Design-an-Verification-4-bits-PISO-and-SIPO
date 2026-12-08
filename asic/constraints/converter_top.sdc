# ==============================================================================
# Synopsys Design Constraints (SDC) for converter_top (SkyWater 130nm HD)
# Target frequency: 100 MHz (Period = 10.000 ns)
# Shared by OpenSTA (Phase 5) and LibreLane / OpenROAD PnR (Phase 6)
# ==============================================================================

current_design converter_top

set CLK_PORT    "clk"
set CLK_PERIOD  10.000
set IN_DLY_MAX  2.000
set IN_DLY_MIN  0.500
set OUT_DLY_MAX 2.000
set OUT_DLY_MIN 0.500

# Primary clock definition (100 MHz, 50% duty cycle)
create_clock -name clk -period $CLK_PERIOD [get_ports $CLK_PORT]

# Clock uncertainty (jitter + pre-CTS skew margin) & transition
set_clock_uncertainty 0.250 [get_clocks clk]
set_clock_transition  0.150 [get_clocks clk]

# Input & Output boundary timing budgets
set non_clk_inputs [all_inputs -no_clocks]
set_input_delay  -max $IN_DLY_MAX  -clock [get_clocks clk] $non_clk_inputs
set_input_delay  -min $IN_DLY_MIN  -clock [get_clocks clk] $non_clk_inputs
set_output_delay -max $OUT_DLY_MAX -clock [get_clocks clk] [all_outputs]
set_output_delay -min $OUT_DLY_MIN -clock [get_clocks clk] [all_outputs]

# Asynchronous active-low reset path exception (handled via recovery/removal)
set_false_path -from [get_ports rst_n]

# Sky130 HD cell driving strength & capacitive output load (pF)
set_driving_cell -lib_cell sky130_fd_sc_hd__inv_2 -pin Y $non_clk_inputs
set_load 0.03344 [all_outputs]
set_max_fanout 10 [current_design]

# On-chip variation (OCV) timing derates
set_timing_derate -early 0.95
set_timing_derate -late  1.05
