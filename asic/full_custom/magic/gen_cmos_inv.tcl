# Generate DRC/LVS-clean cmos_inv leaf cell (SkyWater 130nm, 4.00 um rail height)
set script_dir [file dirname [file normalize [info script]]]
source "$script_dir/magic_common.tcl"

set fc_dir [file normalize "$script_dir/.."]
set mag_dir "$fc_dir/magic"
set out_dir "$fc_dir/results"
set gen_spice_dir "$fc_dir/spice/gen"

load cmos_inv -silent

# Cell width = 2.20 um (all non-rail shapes >= 0.20 um inset from x=0 and x=2.20)
set W 2.20
draw_cell_frame $W

# 1-finger CMOS pair starting at x0 = 1.04 um (pitch = 0.56 um):
#   Left S/D (k=0) at x = 1.04 um -> Source tied to VPWR / VGND
#   Gate     (i=0) at x = 1.32 um -> Input A
#   Right S/D(k=1) at x = 1.60 um -> Drain Output Y
draw_cmos_chain 1.04 1 1 1

# Connect PMOS source (x=1.04) to VPWR and NMOS source (x=1.04) to VGND
paint_rect li1 0.94 3.00 1.14 4.05
draw_viali_m1  1.04 4.00

paint_rect li1 0.94 -0.05 1.14 0.90
draw_viali_m1  1.04 0.00

# Input A poly contact centered at (0.84, 1.72) with flush 0.35um-tall poly bridge to gate at x=1.32
paint_rect poly 0.84 1.545 1.395 1.895
draw_poly_contact_m1 0.84 1.72

# Output Y vertical li1 strap joining NMOS drain and PMOS drain at x = 1.60, with met1 port pad
paint_rect li1 1.50 0.85 1.70 3.05
draw_viali_m1  1.60 2.00

# Explicit ports matching Xschem pin order: A (1), Y (2), VPWR (3), VGND (4)
add_port A    met1 1 0.74 1.62 0.94 1.82
add_port Y    met1 2 1.50 1.90 1.70 2.10
add_port VPWR met1 3 0.10 3.85 2.10 4.15
add_port VGND met1 4 0.10 -0.15 2.10 0.15

verify_and_export_cell cmos_inv $mag_dir $out_dir $gen_spice_dir
quit -noprompt
