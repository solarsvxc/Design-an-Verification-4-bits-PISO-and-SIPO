# Generate DRC/LVS-clean cmos_dffr (CLK RST_N D Q VPWR VGND, W = 28.40 um)
set script_dir [file dirname [file normalize [info script]]]
source "$script_dir/magic_common.tcl"

set fc_dir [file normalize "$script_dir/.."]
set mag_dir "$fc_dir/magic"
set out_dir "$fc_dir/results"
set gen_spice_dir "$fc_dir/spice/gen"

load cmos_dffr -silent

# 10 abutted subcells: W = 2.20*4 + 3.40*4 + 3.00*2 = 28.40 um
place_subcell cmos_inv     u_inv_clkb 0.00
place_subcell cmos_inv     u_inv_clki 2.20
place_subcell cmos_inv     u_inv_d    4.40
place_subcell cmos_tri_inv u_tri_min  6.60
place_subcell cmos_nand2   u_nand_m   10.00
place_subcell cmos_tri_inv u_tri_mfb  13.00
place_subcell cmos_tri_inv u_tri_sin  16.40
place_subcell cmos_nand2   u_nand_s   19.80
place_subcell cmos_tri_inv u_tri_sfb  22.80
place_subcell cmos_inv     u_inv_q    26.20

# Continuous VPWR / VGND rails across W = 28.40 um
paint_rect met1 0.00 -0.24 28.40 0.24
paint_rect met1 0.00  3.76 28.40 4.24

# 7 horizontal met2 tracks (0.45 um pitch)
set TY0 0.58
set TY1 1.03
set TY2 1.48
set TY3 1.93
set TY4 2.38
set TY5 2.83
set TY6 3.28

# Net CLKB: u_inv_clkb.Y (1.60, 2.00) + u_inv_clki.A (3.04, 1.72) -> TY0 (EN @ 9.52, 25.72) & TY6 (ENB @ 15.92, 19.32)
paint_rect met1 1.52 [expr {$TY0 - 0.09}] 1.68 [expr {$TY6 + 0.09}]
draw_via1_m2 1.60 $TY0
draw_via1_m2 1.60 $TY6
connect_m1_to_m2_track 3.04  1.72  $TY0
connect_m1_to_m2_track 9.52  1.535 $TY0
connect_m1_to_m2_track 25.72 1.535 $TY0
connect_m1_to_m2_track 15.92 2.52  $TY6
connect_m1_to_m2_track 19.32 2.52  $TY6
draw_m2_bus $TY0 1.60 25.72
draw_m2_bus $TY6 1.60 19.32

# Net CLKI: u_inv_clki.Y (3.80, 2.00) -> TY1 (EN @ 15.92, 19.32) & TY5 (ENB @ 9.52, 25.72)
paint_rect met1 3.72 [expr {$TY1 - 0.09}] 3.88 [expr {$TY5 + 0.09}]
draw_via1_m2 3.80 $TY1
draw_via1_m2 3.80 $TY5
connect_m1_to_m2_track 15.92 1.535 $TY1
connect_m1_to_m2_track 19.32 1.535 $TY1
connect_m1_to_m2_track 9.52  2.52  $TY5
connect_m1_to_m2_track 25.72 2.52  $TY5
draw_m2_bus $TY1 3.80 19.32
draw_m2_bus $TY5 3.80 25.72

# Track TY2 (1.48): DB (6.00..7.98) and RST_N (12.06..21.86)
connect_m1_to_m2_track 6.00  2.00 $TY2
connect_m1_to_m2_track 7.98  1.72 $TY2
draw_m2_bus $TY2 6.00 7.98

connect_m1_to_m2_track 12.06 1.72 $TY2
connect_m1_to_m2_track 21.86 1.72 $TY2
draw_m2_bus $TY2 12.06 21.86

# Track TY3 (1.93): M_A (9.00..15.40) and S_A (18.80..25.20), plus external pin pads CLK (0.84), D (5.24), Q (27.80)
connect_m1_to_m2_track 9.00  2.00 $TY3
connect_m1_to_m2_track 11.38 1.72 $TY3
connect_m1_to_m2_track 15.40 2.00 $TY3
draw_m2_bus $TY3 9.00 15.40

connect_m1_to_m2_track 18.80 2.00 $TY3
connect_m1_to_m2_track 21.18 1.72 $TY3
connect_m1_to_m2_track 25.20 2.00 $TY3
draw_m2_bus $TY3 18.80 25.20

connect_m1_to_m2_track 0.84  1.72 $TY3
connect_m1_to_m2_track 5.24  1.72 $TY3
connect_m1_to_m2_track 27.80 2.00 $TY3

# Track TY4 (2.38): M_B (12.50..17.78) and QB (22.30..27.04)
draw_via1_m2 12.50 $TY4
paint_rect met1 12.325 2.50 12.58 2.68
connect_m1_to_m2_track 14.38 1.72 $TY4
connect_m1_to_m2_track 17.78 1.72 $TY4
draw_m2_bus $TY4 12.50 17.78

draw_via1_m2 22.30 $TY4
paint_rect met1 22.125 2.50 22.38 2.68
connect_m1_to_m2_track 24.18 1.72 $TY4
connect_m1_to_m2_track 27.04 1.72 $TY4
draw_m2_bus $TY4 22.30 27.04

# Ports matching Xschem order: CLK (1), RST_N (2), D (3), Q (4), VPWR (5), VGND (6)
add_port CLK   met2 1 0.74  1.83 0.94  2.03
add_port RST_N met2 2 16.80 1.38 17.00 1.58
add_port D     met2 3 5.14  1.83 5.34  2.03
add_port Q     met2 4 27.70 1.83 27.90 2.03
add_port VPWR  met1 5 0.10  3.85 28.30 4.15
add_port VGND  met1 6 0.10 -0.15 28.30 0.15

verify_and_export_cell cmos_dffr $mag_dir $out_dir $gen_spice_dir
quit -noprompt
