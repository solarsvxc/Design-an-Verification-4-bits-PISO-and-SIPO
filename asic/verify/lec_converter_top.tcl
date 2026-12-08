# ==============================================================================
# Phase 5A: Formal Logic Equivalence Check (LEC) via Yosys Miter + ABC IC3/PDR
# Compares Golden RTL (p2s_4bit + s2p_4bit + converter_top) against
# post-PnR SkyWater 130nm Gate-Level Netlist (converter_top.nl.v).
# Invoked by: yosys -c asic/verify/lec_converter_top.tcl
# ==============================================================================

yosys -import

set repo_root    [expr {[info exists ::env(REPO_ROOT)]    ? $::env(REPO_ROOT)    : "."}]
set gate_netlist [expr {[info exists ::env(GATE_NETLIST)] ? $::env(GATE_NETLIST) : "$repo_root/asic/semi_custom/results/converter_top/converter_top.nl.v"}]
set sky130_lib   [expr {[info exists ::env(SKY130_LIB)]   ? $::env(SKY130_LIB)   : "/foss/pdks/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"}]
set miter_aig    [expr {[info exists ::env(MITER_AIG)]    ? $::env(MITER_AIG)    : "/tmp/converter_top_miter.aig"}]

if {![file exists $gate_netlist]} {
    puts stderr "ERROR: Gate-level netlist not found at $gate_netlist"
    exit 1
}
if {![file exists $sky130_lib]} {
    puts stderr "ERROR: Sky130 Liberty file not found at $sky130_lib"
    exit 1
}

# --- 1. Elaborate Golden RTL (async reset lowered to synchronous mux + $_DFF_P_) ---
read_verilog "$repo_root/rtl/p2s_4bit.v" "$repo_root/rtl/s2p_4bit.v" "$repo_root/rtl/converter_top.v"
hierarchy -check -top converter_top
yosys proc
flatten
opt -full
async2sync
techmap
dfflegalize -cell {$_DFF_P_} 0
opt -full
opt_clean -purge
stat
design -stash gold

# --- 2. Elaborate Sky130 Gate-Level Netlist (whitebox cell functions from Liberty) ---
read_liberty -ignore_miss_func -ignore_miss_dir -ignore_miss_data_latch $sky130_lib
read_verilog $gate_netlist
# Remove physical-only cells (tap/fill/decap/diode) that carry no logic function
delete converter_top/t:*tapvpwrvgnd* converter_top/t:*fill_* converter_top/t:*decap_* converter_top/t:*diode_*
hierarchy -check -top converter_top
yosys proc
flatten
opt -full
async2sync
techmap
dfflegalize -cell {$_DFF_P_} 0
opt -full
opt_clean -purge
stat
design -stash gate

# --- 3. Build Equivalence Miter (matched by port name) & Export AIGER for IC3/PDR ---
design -copy-from gold -as gold converter_top
design -copy-from gate -as gate converter_top

miter -equiv -flatten gold gate miter
hierarchy -top miter
setundef -init -zero
techmap
opt -full
aigmap
opt_clean -purge
write_aiger -zinit $miter_aig
puts "=== MITER_AIG_READY: $miter_aig ==="
