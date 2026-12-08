# Generate DRC/LVS-clean cmos_mux2 (D0 D1 S Y VPWR VGND, W = 11.20 um)
set script_dir [file dirname [file normalize [info script]]]
source "$script_dir/magic_common.tcl"

set fc_dir [file normalize "$script_dir/.."]
set mag_dir "$fc_dir/magic"
set out_dir "$fc_dir/results"
set gen_spice_dir "$fc_dir/spice/gen"

load cmos_mux2 -silent

# Place 4 abutted subcells: W = 2.20 + 3.40 + 3.40 + 2.20 = 11.20 um
place_subcell cmos_inv     u_inv_s 0.00
place_subcell cmos_tri_inv u_tri0  2.20
place_subcell cmos_tri_inv u_tri1  5.60
place_subcell cmos_inv     u_inv_y 9.00

# Continuous top-level VPWR and VGND rails across W = 11.20 um
paint_rect met1 0.00 -0.24 11.20 0.24
paint_rect met1 0.00  3.76 11.20 4.24

# 7-track met2 Y coordinates: 0.58, 1.03, 1.48, 1.93, 2.38, 2.83, 3.28
set TY0 0.58
set TY1 1.03
set TY2 1.48
set TY3 1.93
set TY5 2.83
set TY6 3.28

# Net S: u_inv_s.A (0.84, 1.72) -> TY0 (u_tri1.EN @ 8.52) and TY5 (u_tri0.ENB @ 5.12)
paint_rect met1 0.76 [expr {$TY0 - 0.09}] 0.92 [expr {$TY5 + 0.09}]
draw_via1_m2 0.84 $TY0
draw_via1_m2 0.84 $TY5
connect_m1_to_m2_track 8.52 1.535 $TY0
connect_m1_to_m2_track 5.12 2.52  $TY5
draw_m2_bus $TY0 0.84 8.52
draw_m2_bus $TY5 0.84 5.12

# Net SB: u_inv_s.Y (1.60, 2.00) -> TY1 (u_tri0.EN @ 5.12) and TY6 (u_tri1.ENB @ 8.52)
paint_rect met1 1.52 [expr {$TY1 - 0.09}] 1.68 [expr {$TY6 + 0.09}]
draw_via1_m2 1.60 $TY1
draw_via1_m2 1.60 $TY6
connect_m1_to_m2_track 5.12 1.535 $TY1
connect_m1_to_m2_track 8.52 2.52  $TY6
draw_m2_bus $TY1 1.60 5.12
draw_m2_bus $TY6 1.60 8.52

# Net YB: u_tri0.Y (4.60, 2.00) + u_tri1.Y (8.00, 2.00) + u_inv_y.A (9.84, 1.72) on TY3 (1.93)
connect_m1_to_m2_track 4.60 2.00 $TY3
connect_m1_to_m2_track 8.00 2.00 $TY3
connect_m1_to_m2_track 9.84 1.72 $TY3
draw_m2_bus $TY3 4.60 9.84

# External pins on met2 (TY2 = 1.48 for D0/D1, TY5 = 2.83 for S, TY3 = 1.93 for Y)
connect_m1_to_m2_track 3.58  1.72 $TY2
connect_m1_to_m2_track 6.98  1.72 $TY2
connect_m1_to_m2_track 10.60 2.00 $TY3

# Ports matching Xschem order: D0 (1), D1 (2), S (3), Y (4), VPWR (5), VGND (6)
add_port D0   met2 1 3.48  1.38 3.68  1.58
add_port D1   met2 2 6.88  1.38 7.08  1.58
add_port S    met2 3 0.74  2.73 0.94  2.93
add_port Y    met2 4 10.50 1.83 10.70 2.03
add_port VPWR met1 5 0.10  3.85 11.10 4.15
add_port VGND met1 6 0.10 -0.15 11.10 0.15

verify_and_export_cell cmos_mux2 $mag_dir $out_dir $gen_spice_dir
quit -noprompt
