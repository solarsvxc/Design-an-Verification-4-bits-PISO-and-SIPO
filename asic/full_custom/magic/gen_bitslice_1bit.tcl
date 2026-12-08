# Generate DRC/LVS-clean bitslice_1bit (clk rst_n sel_i in0_i in1_i q_o VPWR VGND, W = 39.60 um)
set script_dir [file dirname [file normalize [info script]]]
source "$script_dir/magic_common.tcl"

set fc_dir [file normalize "$script_dir/.."]
set mag_dir "$fc_dir/magic"
set out_dir "$fc_dir/results"
set gen_spice_dir "$fc_dir/spice/gen"

load bitslice_1bit -silent

# Place cmos_mux2 (W = 11.20 um) at x = 0.00 and cmos_dffr (W = 28.40 um) abutted at x = 11.20
place_subcell cmos_mux2 u_mux 0.00
place_subcell cmos_dffr u_dff 11.20

# Continuous VPWR and VGND rails across W = 39.60 um
paint_rect met1 0.00 -0.24 39.60 0.24
paint_rect met1 0.00  3.76 39.60 4.24

# Connect u_mux.Y (met2 @ 10.60, 1.93) -> u_dff.D (met2 @ 16.44, 1.93) via clean met2 U-bridge on y = 2.38
paint_rect met2 10.425 1.785 10.775 2.47
paint_rect met2 10.425 2.29  16.615 2.47
paint_rect met2 16.265 1.785 16.615 2.47

# Top-level met2 landing pads over subcell pin locations so ports bind to metal2 in bitslice_1bit
foreach pt {{12.04 1.93} {28.10 1.48} {0.84 2.83} {3.58 1.48} {6.98 1.48} {39.00 1.93}} {
    lassign $pt px py
    paint_rect met2 [expr {$px - 0.175}] [expr {$py - 0.145}] [expr {$px + 0.175}] [expr {$py + 0.145}]
}

# Expose ports matching Xschem order:
# clk (1), rst_n (2), sel_i (3), in0_i (4), in1_i (5), q_o (6), VPWR (7), VGND (8)
add_port clk   met2 1 11.94 1.83 12.14 2.03
add_port rst_n met2 2 28.00 1.38 28.20 1.58
add_port sel_i met2 3 0.74  2.73 0.94  2.93
add_port in0_i met2 4 3.48  1.38 3.68  1.58
add_port in1_i met2 5 6.88  1.38 7.08  1.58
add_port q_o   met2 6 38.90 1.83 39.10 2.03
add_port VPWR  met1 7 0.10  3.85 39.50 4.15
add_port VGND  met1 8 0.10 -0.15 39.50 0.15

verify_and_export_cell bitslice_1bit $mag_dir $out_dir $gen_spice_dir

# Mandatory 2-instance horizontal abutment DRC check before building 4-bit arrays
load bitslice_abut2_check -silent
place_subcell bitslice_1bit u_bs0 0.00
place_subcell bitslice_1bit u_bs1 39.60
select top cell
box values -5um -5um 90um 10um
expand
drc on
drc check
drc catchup
set abut2_drc [drc list count total]
if {$abut2_drc > 0} {
    puts stderr "ABUT2 DRC FAILED ($abut2_drc): [drc listall why]"
}
set rfp [open "$out_dir/bitslice_1bit_drc.rpt" a]
puts $rfp "ABUT2_DRC_ERRORS=$abut2_drc"
close $rfp

quit -noprompt
