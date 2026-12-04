#-------------------------------------------------------------------------------
# Script : sim/modelsim/run_core.do
# Usage  : vsim -c -do sim/modelsim/run_core.do
# Purpose: Compile & run Tier-1 Verilog-2001 tb_converter_core.v in ModelSim/Questa
#-------------------------------------------------------------------------------

onerror {quit -code 1 -f}
onbreak {resume}

if {[file exists work]} {
    vdel -lib work -all
}
vlib work
vmap work work

file mkdir sim/icarus

vlog -vlog01compat +acc \
    rtl/p2s_4bit.v \
    rtl/s2p_4bit.v \
    rtl/converter_top.v \
    tb/verilog/tb_converter_core.v

vsim -voptargs="+acc" work.tb_converter_core
run -all
quit -f
