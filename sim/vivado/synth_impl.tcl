#-------------------------------------------------------------------------------
# Script : sim/vivado/synth_impl.tcl
# Usage  : vivado -mode batch -source sim/vivado/synth_impl.tcl
# Target : Digilent Basys3 (xc7a35tcpg236-1) @ 100 MHz
# Outputs: sim/vivado/reports/{utilization.rpt, timing_summary.rpt, drc.rpt}
#-------------------------------------------------------------------------------

set script_dir [file dirname [file normalize [info script]]]
set repo_root  [file normalize [file join $script_dir .. ..]]
set rpt_dir    [file join $script_dir reports]
file mkdir $rpt_dir

set part_name "xc7a35tcpg236-1"
puts "\[INFO\] Repository root : $repo_root"
puts "\[INFO\] Target FPGA part: $part_name"

# Read shared Verilog-2001 RTL and Basys3 constraints
read_verilog [list \
    [file join $repo_root rtl p2s_4bit.v] \
    [file join $repo_root rtl s2p_4bit.v] \
    [file join $repo_root rtl converter_top.v] \
]
read_xdc [file join $repo_root constraints converter_top.xdc]

# Run Synthesis
synth_design -top converter_top -part $part_name -flatten_hierarchy rebuilt

# Run Implementation (Opt -> Place -> PhysOpt -> Route)
opt_design
place_design
phys_opt_design
route_design

# Generate Signoff Reports
set util_rpt   [file join $rpt_dir utilization.rpt]
set timing_rpt [file join $rpt_dir timing_summary.rpt]
set drc_rpt    [file join $rpt_dir drc.rpt]

report_utilization    -file $util_rpt
report_timing_summary -delay_type min_max -report_unconstrained -check_timing_verbose -max_paths 10 -file $timing_rpt
report_drc            -file $drc_rpt

# Verify Positive Setup & Hold Slack (WNS >= 0, WHS >= 0)
set setup_paths [get_timing_paths -max_paths 1 -nworst 1 -setup]
set hold_paths  [get_timing_paths -max_paths 1 -nworst 1 -hold]
set wns [get_property SLACK $setup_paths]
set whs [get_property SLACK $hold_paths]

puts "\[INFO\] Post-Route WNS = ${wns} ns | WHS = ${whs} ns"
if {$wns < 0.0 || $whs < 0.0} {
    puts "\[ERROR\] Timing closure failed (WNS=${wns} ns, WHS=${whs} ns)."
    exit 1
}

puts "\[PASS\] Vivado Synthesis & Implementation succeeded. Reports saved in $rpt_dir"
exit 0
