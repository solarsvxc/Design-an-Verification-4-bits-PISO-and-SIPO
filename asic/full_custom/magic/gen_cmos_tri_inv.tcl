# Generate DRC/LVS-clean cmos_tri_inv leaf cell (A EN ENB Y VPWR VGND, W = 3.40 um)
set script_dir [file dirname [file normalize [info script]]]
source "$script_dir/magic_common.tcl"

set fc_dir [file normalize "$script_dir/.."]
set mag_dir "$fc_dir/magic"
set out_dir "$fc_dir/results"
set gen_spice_dir "$fc_dir/spice/gen"

load cmos_tri_inv -silent

set W 3.40
draw_cell_frame $W

# 2-finger diffusions: xsd0=1.04, xg0=1.38 (A), xsd1=1.72 (internal), xg1=2.06 (ENB/EN), xsd2=2.40 (Y)
paint_rect pdiff 0.87 2.25 2.57 3.25
paint_rect ndiff 0.87 0.75 2.57 1.25

# Shared Gate A at xg0 = 1.38
paint_rect poly 1.305 0.53 1.455 3.47
draw_poly_contact_m1 1.38 1.72

# Split Gate 1 at xg1 = 2.06:
#   NMOS gate (EN): vertical poly y=0.53..1.66, horizontal poly arm y=1.36..1.71 out to x=2.92
paint_rect poly 1.985 0.53  2.135 1.71
paint_rect poly 1.985 1.36  3.085 1.71
draw_poly_contact_m1 2.92 1.535

#   PMOS gate (ENB): vertical poly y=2.07..3.66, horizontal poly arm above pdiff y=3.36..3.66 out to x=2.92,
#   then down at x=2.845..2.995 to pad at (2.92, 2.52)
paint_rect poly 1.985 2.07  2.135 3.66
paint_rect poly 1.985 3.36  2.995 3.66
paint_rect poly 2.845 2.345 2.995 3.66
draw_poly_contact_m1 2.92 2.52

# Left S/D ties at xsd0 = 1.04 -> VPWR / VGND
paint_rect pdc 0.955 2.665 1.125 2.835
paint_rect li1 0.925 2.45  1.155 4.05
draw_viali_m1  1.04  4.00

paint_rect ndc 0.955 0.915 1.125 1.085
paint_rect li1 0.925 -0.05 1.155 1.19
draw_viali_m1  1.04  0.00

# Right S/D drains at xsd2 = 2.40 -> joined on li1 for output Y (0.295 um clear of EN/ENB li1 at 2.785)
paint_rect pdc 2.315 2.665 2.485 2.835
paint_rect ndc 2.315 0.915 2.485 1.085
paint_rect li1 2.29  0.81  2.49  3.05
draw_viali_m1  2.40  2.00

# Ports: A (1), EN (2), ENB (3), Y (4), VPWR (5), VGND (6)
add_port A    met1 1 1.28 1.62  1.48 1.82
add_port EN   met1 2 2.82 1.435 3.02 1.635
add_port ENB  met1 3 2.82 2.42  3.02 2.62
add_port Y    met1 4 2.30 1.90  2.50 2.10
add_port VPWR met1 5 0.10 3.85  3.30 4.15
add_port VGND met1 6 0.10 -0.15 3.30 0.15

verify_and_export_cell cmos_tri_inv $mag_dir $out_dir $gen_spice_dir
quit -noprompt
