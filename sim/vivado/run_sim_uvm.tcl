#-------------------------------------------------------------------------------
# Script : sim/vivado/run_sim_uvm.tcl
# Usage  : vivado -mode batch -source sim/vivado/run_sim_uvm.tcl
# Purpose: Compile & run all 5 Tier-2 UVM 1.2 + SVA tests across LSB_FIRST=1 & 0
#-------------------------------------------------------------------------------

set script_dir [file dirname [file normalize [info script]]]
set repo_root  [file normalize [file join $script_dir .. ..]]
cd $repo_root

puts "\[1/3\] Compiling shared RTL & UVM 1.2 + SVA files with xvlog..."
exec xvlog -work work \
    rtl/p2s_4bit.v \
    rtl/s2p_4bit.v \
    rtl/converter_top.v >@stdout 2>@stderr

exec xvlog -sv -work work -L uvm \
    -i tb/uvm \
    -d ENABLE_SVA \
    tb/common/converter_if.sv \
    tb/uvm/conv_pkg.sv \
    tb/uvm/tb_top_uvm.sv >@stdout 2>@stderr

set uvm_tests [list \
    conv_sanity_test \
    conv_back2back_test \
    conv_random_indep_test \
    conv_loopback_reset_test \
    conv_full_cov_test \
]

foreach lsb {1 0} {
    set snap_name "uvm_lsb${lsb}_snap"
    puts "\[2/3\] Elaborating tb_top_uvm (LSB_FIRST=${lsb}) -> ${snap_name}..."
    exec xelab work.tb_top_uvm \
        -L uvm \
        -generic_top "LSB_FIRST=1'b${lsb}" \
        -s $snap_name \
        -timescale 1ns/1ps \
        -debug typical >@stdout 2>@stderr

    foreach test_name $uvm_tests {
        puts "\[3/3\] Running ${test_name} (LSB_FIRST=${lsb})..."
        set sim_log [exec xsim $snap_name -testplusarg "UVM_TESTNAME=${test_name}" -runall]
        puts $sim_log

        if {![regexp {UVM_ERROR\s*:\s*0\M} $sim_log] || ![regexp {UVM_FATAL\s*:\s*0\M} $sim_log]} {
            puts "\[ERROR\] ${test_name} (LSB_FIRST=${lsb}) reported non-zero UVM_ERROR/UVM_FATAL!"
            exit 1
        }
    }
}

puts "\[PASS\] All 10 UVM 1.2 + SVA runs (5 tests x LSB_FIRST=1/0) passed on Vivado xsim!"
exit 0
