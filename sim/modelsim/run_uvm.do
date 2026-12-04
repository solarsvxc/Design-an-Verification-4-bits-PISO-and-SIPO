#-------------------------------------------------------------------------------
# Script : sim/modelsim/run_uvm.do
# Usage  : vsim -c -do sim/modelsim/run_uvm.do
# Purpose: Compile & run all 5 Tier-2 UVM 1.2 + SVA tests across LSB_FIRST=1 & 0
#          in Questa / ModelSim SE with functional coverage report
#-------------------------------------------------------------------------------

onerror {quit -code 1 -f}
onbreak {resume}
onfinish stop

if {[file exists work]} {
    vdel -lib work -all
}
vlib work
vmap work work

# Compile shared Verilog-2001 RTL
vlog -vlog01compat \
    rtl/p2s_4bit.v \
    rtl/s2p_4bit.v \
    rtl/converter_top.v

# Compile SVA interface, UVM package (.svh included via conv_pkg.sv), and top TB
vlog -sv +incdir+tb/uvm +define+ENABLE_SVA \
    tb/common/converter_if.sv \
    tb/uvm/conv_pkg.sv \
    tb/uvm/tb_top_uvm.sv

set uvm_tests [list \
    conv_sanity_test \
    conv_back2back_test \
    conv_random_indep_test \
    conv_loopback_reset_test \
    conv_full_cov_test \
]

foreach lsb {1 0} {
    foreach test_name $uvm_tests {
        echo "=================================================================="
        echo " Running Questa UVM: TEST=${test_name} | LSB_FIRST=${lsb}"
        echo "=================================================================="
        vsim -coverage -voptargs="+acc" -gLSB_FIRST=$lsb work.tb_top_uvm +UVM_TESTNAME=$test_name
        run -all
        if {$test_name eq "conv_full_cov_test"} {
            coverage report -detail -cvg
        }
        quit -sim
    }
}

echo "\[PASS\] Completed all 10 Questa UVM 1.2 + SVA runs (5 tests x LSB_FIRST=1/0)."
quit -f
