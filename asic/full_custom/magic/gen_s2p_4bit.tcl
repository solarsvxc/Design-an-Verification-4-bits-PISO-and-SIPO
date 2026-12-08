# ==============================================================================
# Full-Custom SkyWater 130nm Layout Generator: s2p_4bit (Compact 3-Row Macro)
# Ports: clk rst_n serial_valid_i serial_i data_ready_o p_data_o[3:0] VPWR VGND
# Row 0 (y =  0.00.. 4.00): 3x cmos_dffr + 13 static CMOS control gates
# ChanA (y =  4.80..19.20): 19 horizontal met2 tracks
# Row 1 (y = 20.80..24.80): 3x bitslice_1bit (u_sr2..u_sr0 staging shift reg)
# ChanB (y = 25.60..31.20): 8 horizontal met2 tracks
# Row 2 (y = 32.80..36.80): 4x bitslice_1bit (u_pd3..u_pd0 output hold reg)
# Top   (y = 37.60..38.40): Row 2 clk/rst_n buses bridged at x=143.0/144.6
# ==============================================================================
set script_dir [file dirname [file normalize [info script]]]
source "$script_dir/magic_common.tcl"

set fc_dir [file normalize "$script_dir/.."]
set mag_dir "$fc_dir/magic"
set out_dir "$fc_dir/results"
set gen_spice_dir "$fc_dir/spice/gen"

load s2p_4bit -silent

set W_ROW 158.40
set Y_R0   0.00
set Y_R1  20.80
set Y_R2  32.80

# --- Continuous NWELL & Power Rails for Rows 0, 1, 2 ---
foreach yr [list $Y_R0 $Y_R1 $Y_R2] {
    paint_rect nwell -0.20 [expr {$yr + 1.90}] [expr {$W_ROW + 0.20}] [expr {$yr + 4.44}]
    paint_rect met1  -1.20 [expr {$yr - 0.24}] $W_ROW                 [expr {$yr + 0.24}]
    paint_rect met1   0.00 [expr {$yr + 3.76}] [expr {$W_ROW + 1.20}] [expr {$yr + 4.24}]
}

# Left VGND vertical met1 power bus (-1.20..-0.60) & Right VPWR vertical met1 power bus (159.00..159.60)
paint_rect met1 -1.20              [expr {$Y_R0 - 0.24}] -0.60               [expr {$Y_R2 + 0.24}]
paint_rect met1 [expr {$W_ROW+0.60}] [expr {$Y_R0 + 3.76}] [expr {$W_ROW+1.20}] [expr {$Y_R2 + 4.24}]

# --- Row 0 Placement: 3x cmos_dffr + 13 control gates ---
place_subcell cmos_dffr u_dff_cnt0  0.00 $Y_R0
place_subcell cmos_dffr u_dff_cnt1 28.40 $Y_R0
place_subcell cmos_dffr u_dff_drdy 56.80 $Y_R0

set gx_sv_n    86.00
set gx_cnt0_n  89.60
set gx_cnt1_n  93.20
set gx_c0_t1   96.80
set gx_c0_t2  101.20
set gx_cnt0_d 105.60
set gx_inc1_n 110.00
set gx_inc1   114.40
set gx_c1_t1  118.00
set gx_c1_t2  122.40
set gx_cnt1_d 126.80
set gx_drdy_n 131.20
set gx_drdy_d 135.60

place_subcell cmos_inv   u_sv_n   $gx_sv_n   $Y_R0
place_subcell cmos_inv   u_cnt0_n $gx_cnt0_n $Y_R0
place_subcell cmos_inv   u_cnt1_n $gx_cnt1_n $Y_R0
place_subcell cmos_nand2 u_c0_t1  $gx_c0_t1  $Y_R0
place_subcell cmos_nand2 u_c0_t2  $gx_c0_t2  $Y_R0
place_subcell cmos_nand2 u_cnt0_d $gx_cnt0_d $Y_R0
place_subcell cmos_nand2 u_inc1_n $gx_inc1_n $Y_R0
place_subcell cmos_inv   u_inc1   $gx_inc1   $Y_R0
place_subcell cmos_nand2 u_c1_t1  $gx_c1_t1  $Y_R0
place_subcell cmos_nand2 u_c1_t2  $gx_c1_t2  $Y_R0
place_subcell cmos_nand2 u_cnt1_d $gx_cnt1_d $Y_R0
place_subcell cmos_nand2 u_drdy_n $gx_drdy_n $Y_R0
place_subcell cmos_inv   u_drdy_d $gx_drdy_d $Y_R0

# --- Row 1 Placement: 3x bitslice_1bit (u_sr2..u_sr0) ---
set bx3   0.00
set bx2  39.60
set bx1  79.20
set bx0 118.80

place_subcell bitslice_1bit u_sr2 $bx3 $Y_R1
place_subcell bitslice_1bit u_sr1 $bx2 $Y_R1
place_subcell bitslice_1bit u_sr0 $bx1 $Y_R1

# --- Row 2 Placement: 4x bitslice_1bit (u_pd3..u_pd0) ---
place_subcell bitslice_1bit u_pd3 $bx3 $Y_R2
place_subcell bitslice_1bit u_pd2 $bx2 $Y_R2
place_subcell bitslice_1bit u_pd1 $bx1 $Y_R2
place_subcell bitslice_1bit u_pd0 $bx0 $Y_R2

# Pin coordinate helpers (identical spacing discipline to p2s_4bit)
proc dff_clk  {x y} { return [list m2 [expr {$x +  0.84}] [expr {$y + 1.93}] [expr {$x +  0.84}]] }
proc dff_d    {x y} { return [list m2 [expr {$x +  5.24}] [expr {$y + 1.93}] [expr {$x +  5.24}]] }
proc dff_rst  {x y} { return [list m2 [expr {$x + 16.90}] [expr {$y + 1.48}] [expr {$x + 16.90}]] }
proc dff_q    {x y} { return [list m2 [expr {$x + 27.80}] [expr {$y + 1.93}] [expr {$x + 27.80}]] }

proc bs_sel   {x y} { return [list m2 [expr {$x +  0.84}] [expr {$y + 2.83}] [expr {$x +  0.84}]] }
proc bs_in0   {x y} { return [list m2 [expr {$x +  3.58}] [expr {$y + 1.48}] [expr {$x +  3.58}]] }
proc bs_in1   {x y} { return [list m2 [expr {$x +  6.98}] [expr {$y + 1.48}] [expr {$x +  6.98}]] }
proc bs_clk   {x y} { return [list m2 [expr {$x + 12.04}] [expr {$y + 1.93}] [expr {$x + 12.04}]] }
proc bs_rst   {x y} { return [list m2 [expr {$x + 28.10}] [expr {$y + 1.48}] [expr {$x + 28.10}]] }
proc bs_q     {x y} { return [list m2 [expr {$x + 39.00}] [expr {$y + 1.93}] [expr {$x + 39.00}]] }

proc g2_a     {x y} { return [list m1 [expr {$x + 1.38}] [expr {$y + 1.72}] [expr {$x + 1.08}]] }
proc g2_b     {x y} { return [list m1 [expr {$x + 2.06}] [expr {$y + 1.72}] [expr {$x + 2.06}]] }
proc g2_y     {x y} { return [list m1 [expr {$x + 2.50}] [expr {$y + 2.75}] [expr {$x + 2.90}]] }

proc inv_a    {x y} { return [list m1 [expr {$x + 0.84}] [expr {$y + 1.72}] [expr {$x + 0.84}]] }
proc inv_y    {x y} { return [list m1 [expr {$x + 1.60}] [expr {$y + 2.00}] [expr {$x + 1.80}]] }

# --- Vertical met3 Bridges in Empty Right Corridor (x = 141.40 drdy_d, 143.00 clk, 144.60 rst_n) ---
# clk: Row 0 (4.80) <-> Row 1 (25.60) <-> Row 2 (37.60)
route_channel_net  4.80 [list [dff_clk 0.00 $Y_R0] [dff_clk 28.40 $Y_R0] [dff_clk 56.80 $Y_R0] \
                              [list m2 143.00 25.60 143.00]]
route_channel_net 25.60 [list [bs_clk $bx3 $Y_R1] [bs_clk $bx2 $Y_R1] [bs_clk $bx1 $Y_R1] \
                              [list m2 143.00 37.60 143.00]]
route_channel_net 37.60 [list [bs_clk $bx3 $Y_R2] [bs_clk $bx2 $Y_R2] [bs_clk $bx1 $Y_R2] [bs_clk $bx0 $Y_R2] \
                              [list m2 143.00 37.60 143.00]]

# rst_n: Row 0 (5.60) <-> Row 1 (26.40) <-> Row 2 (38.40)
route_channel_net  5.60 [list [dff_rst 0.00 $Y_R0] [dff_rst 28.40 $Y_R0] [dff_rst 56.80 $Y_R0] \
                              [list m2 144.60 26.40 144.60]]
route_channel_net 26.40 [list [bs_rst $bx3 $Y_R1] [bs_rst $bx2 $Y_R1] [bs_rst $bx1 $Y_R1] \
                              [list m2 144.60 38.40 144.60]]
route_channel_net 38.40 [list [bs_rst $bx3 $Y_R2] [bs_rst $bx2 $Y_R2] [bs_rst $bx1 $Y_R2] [bs_rst $bx0 $Y_R2] \
                              [list m2 144.60 38.40 144.60]]

# --- Channel A (y = 6.40 .. 19.20): Control Logic & serial_valid_i ---
route_channel_net  6.40 [list [dff_q 0.00 $Y_R0] [inv_a $gx_cnt0_n $Y_R0] [g2_b $gx_c0_t2 $Y_R0] [g2_b $gx_inc1_n $Y_R0]]
route_channel_net  7.20 [list [inv_y $gx_cnt0_n $Y_R0] [g2_b $gx_c0_t1 $Y_R0]]
route_channel_net  8.00 [list [dff_q 28.40 $Y_R0] [inv_a $gx_cnt1_n $Y_R0] [g2_b $gx_c1_t2 $Y_R0] [g2_b $gx_drdy_n $Y_R0]]
route_channel_net  8.80 [list [inv_y $gx_cnt1_n $Y_R0] [g2_b $gx_c1_t1 $Y_R0]]
route_channel_net  9.60 [list [inv_y $gx_sv_n $Y_R0] [g2_a $gx_c0_t2 $Y_R0]]
route_channel_net 10.40 [list [g2_y $gx_c0_t1 $Y_R0] [g2_a $gx_cnt0_d $Y_R0]]
route_channel_net 11.20 [list [g2_y $gx_c0_t2 $Y_R0] [g2_b $gx_cnt0_d $Y_R0]]
route_channel_net 12.00 [list [g2_y $gx_cnt0_d $Y_R0] [dff_d 0.00 $Y_R0]]
route_channel_net 12.80 [list [g2_y $gx_inc1_n $Y_R0] [inv_a $gx_inc1 $Y_R0] [g2_a $gx_c1_t2 $Y_R0]]
route_channel_net 13.60 [list [inv_y $gx_inc1 $Y_R0] [g2_a $gx_c1_t1 $Y_R0] [g2_a $gx_drdy_n $Y_R0]]
route_channel_net 14.40 [list [g2_y $gx_c1_t1 $Y_R0] [g2_a $gx_cnt1_d $Y_R0]]
route_channel_net 15.20 [list [g2_y $gx_c1_t2 $Y_R0] [g2_b $gx_cnt1_d $Y_R0]]
route_channel_net 16.00 [list [g2_y $gx_cnt1_d $Y_R0] [dff_d 28.40 $Y_R0]]
route_channel_net 16.80 [list [g2_y $gx_drdy_n $Y_R0] [inv_a $gx_drdy_d $Y_R0]]
# drdy_d: Row 0 u_drdy_d.Y -> u_dff_drdy.D + bridge @ x=141.40 up to Channel B (30.40)
route_channel_net 17.60 [list [inv_y $gx_drdy_d $Y_R0] [dff_d 56.80 $Y_R0] [list m2 141.40 30.40 141.40]]
# data_ready_o: u_dff_drdy.Q (x=84.60)
route_channel_net 18.40 [list [dff_q 56.80 $Y_R0]]
# serial_valid_i: top track of Channel A (19.20) -> feeds Row 0 gates & Row 1 u_sr2..0.sel_i
route_channel_net 19.20 [list [inv_a $gx_sv_n $Y_R0] [g2_a $gx_c0_t1 $Y_R0] [g2_a $gx_inc1_n $Y_R0] \
                              [bs_sel $bx3 $Y_R1] [bs_sel $bx2 $Y_R1] [bs_sel $bx1 $Y_R1]]

# --- Channel B (y = 27.20 .. 31.20): Shift Register -> Output Hold Register ---
# 27.20: serial_i -> u_sr2.in1_i & u_pd3.in1_i
route_channel_net 27.20 [list [bs_in1 $bx3 $Y_R1] [bs_in1 $bx3 $Y_R2]]
# 28.00: sr2 -> u_sr2.q_o, u_sr2.in0_i (hold), u_sr1.in1_i (shift), u_pd2.in1_i (capture)
route_channel_net 28.00 [list [bs_q $bx3 $Y_R1] [bs_in0 $bx3 $Y_R1] [bs_in1 $bx2 $Y_R1] [bs_in1 $bx2 $Y_R2]]
# 28.80: sr1 -> u_sr1.q_o, u_sr1.in0_i (hold), u_sr0.in1_i (shift), u_pd1.in1_i (capture)
route_channel_net 28.80 [list [bs_q $bx2 $Y_R1] [bs_in0 $bx2 $Y_R1] [bs_in1 $bx1 $Y_R1] [bs_in1 $bx1 $Y_R2]]
# 29.60: sr0 -> u_sr0.q_o, u_sr0.in0_i (hold), u_pd0.in1_i (capture)
route_channel_net 29.60 [list [bs_q $bx1 $Y_R1] [bs_in0 $bx1 $Y_R1] [bs_in1 $bx0 $Y_R2]]
# 30.40: drdy_d -> u_pd3..0.sel_i (driven from bridge @ x=141.40)
route_channel_net 30.40 [list [list m2 141.40 30.40 141.40] \
                              [bs_sel $bx3 $Y_R2] [bs_sel $bx2 $Y_R2] [bs_sel $bx1 $Y_R2] [bs_sel $bx0 $Y_R2]]
# 31.20: 4 non-overlapping output hold loops for p_data_o[3:0]
route_channel_net 31.20 [list [bs_q $bx3 $Y_R2] [bs_in0 $bx3 $Y_R2]]
route_channel_net 31.20 [list [bs_q $bx2 $Y_R2] [bs_in0 $bx2 $Y_R2]]
route_channel_net 31.20 [list [bs_q $bx1 $Y_R2] [bs_in0 $bx1 $Y_R2]]
route_channel_net 31.20 [list [bs_q $bx0 $Y_R2] [bs_in0 $bx0 $Y_R2]]

# --- Exposed Ports (exact Xschem pin order 1..11) ---
add_port clk            met2  1  0.64  4.65  1.04  4.95
add_port rst_n          met2  2 16.70  5.45 17.10  5.75
add_port serial_valid_i met2  3  0.64 19.05  1.04 19.35
add_port serial_i       met2  4  6.78 27.05  7.18 27.35
add_port data_ready_o   met2  5 84.40 18.25 84.80 18.55
add_port {p_data_o[3]}  met2  6 38.80 31.05 39.20 31.35
add_port {p_data_o[2]}  met2  7 78.40 31.05 78.80 31.35
add_port {p_data_o[1]}  met2  8 118.00 31.05 118.40 31.35
add_port {p_data_o[0]}  met2  9 157.60 31.05 158.00 31.35
add_port VPWR           met1 10 [expr {$W_ROW+0.65}] [expr {$Y_R0+4.00}] [expr {$W_ROW+1.15}] [expr {$Y_R2+4.00}]
add_port VGND           met1 11 -1.15               [expr {$Y_R0+0.00}] -0.65               [expr {$Y_R2+0.00}]

verify_and_export_cell s2p_4bit $mag_dir $out_dir $gen_spice_dir
quit -noprompt
