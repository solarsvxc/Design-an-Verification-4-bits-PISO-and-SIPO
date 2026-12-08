# Generate DRC/LVS-clean cmos_nor2 leaf cell (A B Y VPWR VGND, W = 3.00 um)
# 2 PMOS series (W=1.50um, L=0.15um) + 2 NMOS parallel (W=0.50um, L=0.15um)
set script_dir [file dirname [file normalize [info script]]]
source "$script_dir/magic_common.tcl"

set fc_dir [file normalize "$script_dir/.."]
set mag_dir "$fc_dir/magic"
set out_dir "$fc_dir/results"
set gen_spice_dir "$fc_dir/spice/gen"

load cmos_nor2 -silent

set W 3.00
draw_cell_frame $W

# 2-finger active diffusions: xsd0=1.04, xg0=1.38 (A), xsd1=1.72, xg1=2.06 (B), xsd2=2.40
paint_rect pdiff 0.87 2.08 2.57 3.58
paint_rect ndiff 0.87 0.75 2.57 1.25

# Gate A at xg0 = 1.38, Gate B at xg1 = 2.06
paint_rect poly 1.305 0.53 1.455 3.73
draw_poly_contact_m1 1.38 1.72

paint_rect poly 1.985 0.53 2.135 3.73
draw_poly_contact_m1 2.06 1.72

# PMOS series S/D contacts: xsd0=1.04 (VPWR), xsd1=1.72 (uncontacted P_MID), xsd2=2.40 (Y)
paint_rect pdc 0.955 2.745 1.125 2.915
paint_rect li1 0.925 2.50  1.155 4.05
draw_viali_m1  1.04  4.00

paint_rect pdc 2.315 2.745 2.485 2.915
paint_rect li1 2.285 2.50  2.515 3.15
draw_viali_m1  2.40  2.83

# NMOS parallel S/D contacts: xsd0=1.04 (VGND), xsd1=1.72 (Y), xsd2=2.40 (VGND)
foreach xsd {1.04 2.40} {
    paint_rect ndc [expr {$xsd - 0.085}] 0.915 [expr {$xsd + 0.085}] 1.085
    paint_rect li1 [expr {$xsd - 0.115}] -0.05 [expr {$xsd + 0.115}] 1.19
    draw_viali_m1  $xsd 0.00
}
paint_rect ndc 1.635 0.915 1.805 1.085
paint_rect li1 1.605 0.81  1.835 1.19
draw_viali_m1  1.72  0.98

# Join NMOS Y (1.72, 0.98) and PMOS Y (2.40, 2.83) cleanly on met1 (clear of Gate B met1)
paint_rect met1 1.72 0.89 2.58 1.07
paint_rect met1 2.42 0.89 2.58 2.92

# Ports: A (1), B (2), Y (3), VPWR (4), VGND (5) — matches cmos_nand2 pin grid
add_port A    met1 1 1.28 1.62 1.48 1.82
add_port B    met1 2 1.96 1.62 2.16 1.82
add_port Y    met1 3 2.42 1.90 2.58 2.10
add_port VPWR met1 4 0.10 3.85 2.90 4.15
add_port VGND met1 5 0.10 -0.15 2.90 0.15

verify_and_export_cell cmos_nor2 $mag_dir $out_dir $gen_spice_dir
quit -noprompt
