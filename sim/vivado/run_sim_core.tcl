#-------------------------------------------------------------------------------
# Script : sim/vivado/run_sim_core.tcl
# Usage  : vivado -mode batch -source sim/vivado/run_sim_core.tcl
# Purpose: Compile & run Tier-1 Verilog-2001 tb_converter_core.v on Vivado xsim
#-------------------------------------------------------------------------------

set script_dir [file dirname [file normalize [info script]]]
set repo_root  [file normalize [file join $script_dir .. ..]]
cd $repo_root
file mkdir [file join $repo_root sim icarus]

puts "\[1/3\] Compiling Verilog-2001 RTL & Core Testbench with xvlog..."
exec xvlog -work work \
    rtl/p2s_4bit.v \
    rtl/s2p_4bit.v \
    rtl/converter_top.v \
    tb/verilog/tb_converter_core.v >@stdout 2>@stderr

puts "\[2/3\] Elaborating tb_converter_core with xelab..."
exec xelab work.tb_converter_core \
    -s core_sim_snap \
    -timescale 1ns/1ps \
    -debug typical >@stdout 2>@stderr

puts "\[3/3\] Running xsim..."
set sim_out [exec xsim core_sim_snap -runall]
puts $sim_out

if {![regexp {RESULT:\s+PASS} $sim_out]} {
    puts "\[ERROR\] Core simulation on xsim did not report RESULT: PASS!"
    exit 1
}

puts "\[PASS\] Vivado xsim Core simulation passed!"
exit 0
