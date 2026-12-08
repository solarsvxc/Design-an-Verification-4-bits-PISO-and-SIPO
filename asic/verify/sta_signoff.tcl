# ==============================================================================
# Phase 5B: Standalone Post-Route Static Timing Analysis (OpenSTA) & SDF Export
# Checks Setup (max), Hold (min), Clock Skew, Power, and exports converter_top.sdf
# Invoked by: sta -exit asic/verify/sta_signoff.tcl
# ==============================================================================

set repo_root    [expr {[info exists ::env(REPO_ROOT)]    ? $::env(REPO_ROOT)    : "."}]
set corner_name  [expr {[info exists ::env(STA_CORNER)]   ? $::env(STA_CORNER)   : "tt_025C_1v80"}]
set sky130_lib   [expr {[info exists ::env(SKY130_LIB)]   ? $::env(SKY130_LIB)   : "/foss/pdks/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"}]
set gate_netlist [expr {[info exists ::env(GATE_NETLIST)] ? $::env(GATE_NETLIST) : "$repo_root/asic/semi_custom/results/converter_top/converter_top.nl.v"}]
set spef_file    [expr {[info exists ::env(SPEF_FILE)]    ? $::env(SPEF_FILE)    : "$repo_root/asic/semi_custom/results/converter_top/converter_top.spef"}]
set sdc_file     [expr {[info exists ::env(SDC_FILE)]     ? $::env(SDC_FILE)     : "$repo_root/asic/constraints/converter_top.sdc"}]
set sdf_out      [expr {[info exists ::env(SDF_OUT)]      ? $::env(SDF_OUT)      : ""}]

puts "======================================================================"
puts " OpenSTA Signoff Corner : $corner_name"
puts " Liberty                : $sky130_lib"
puts " Netlist                : $gate_netlist"
puts " SPEF                   : $spef_file"
puts " SDC                    : $sdc_file"
puts "======================================================================"

read_liberty $sky130_lib
read_verilog $gate_netlist
link_design converter_top

if {[file exists $spef_file]} {
    read_spef $spef_file
} else {
    puts "WARNING: SPEF not found ($spef_file) — running pre-route wire-load STA."
}

read_sdc $sdc_file

puts "\n--- [1] Worst Setup (Max Delay) Paths ---"
report_checks -path_delay max -group_path_count 5 -fields {slew cap input_pins fanout} -digits 4

puts "\n--- [2] Worst Hold (Min Delay) Paths ---"
report_checks -path_delay min -group_path_count 5 -fields {slew cap input_pins fanout} -digits 4

puts "\n--- [3] Timing Summary (WNS / TNS) & Clock Skew ---"
report_wns -digits 4
report_tns -digits 4
report_clock_skew -digits 4

puts "\n--- [4] Power Estimate ---"
report_power -digits 6

if {$sdf_out ne ""} {
    puts "\n--- [5] Writing Post-Route SDF -> $sdf_out ---"
    write_sdf -divider / -include_typ $sdf_out
}

set setup_wns [sta::worst_slack -max]
set hold_wns  [sta::worst_slack -min]
puts [format "\nSTA_SUMMARY corner=%s setup_wns=%.4f hold_wns=%.4f" $corner_name $setup_wns $hold_wns]

if {$setup_wns < 0.0 || $hold_wns < 0.0} {
    puts stderr [format "STA_FAIL corner=%s setup_wns=%.4f hold_wns=%.4f" $corner_name $setup_wns $hold_wns]
    exit 1
}

puts "STA_PASS corner=$corner_name"
