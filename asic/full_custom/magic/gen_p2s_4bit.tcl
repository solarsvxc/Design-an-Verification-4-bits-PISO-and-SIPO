# ==============================================================================
# Full-Custom SkyWater 130nm Layout Generator: p2s_4bit (Compact 2-Row Macro)
# Ports: clk rst_n load_i p_data_i[3:0] ready_o serial_valid_o serial_o done_o VPWR VGND
# Row 0 (y =  0.00.. 4.00): 3x cmos_dffr + 12 static CMOS control gates
# Channel (y = 4.80..19.20): 19 horizontal met2 tracks @ 0.80 um pitch, met3 taps
# Row 1 (y = 20.80..24.80): 4x bitslice_1bit (u_bs3..u_bs0), W = 158.40 um
# ==============================================================================
set script_dir [file dirname [file normalize [info script]]]
source "$script_dir/magic_common.tcl"

set fc_dir [file normalize "$script_dir/.."]
set mag_dir "$fc_dir/magic"
set out_dir "$fc_dir/results"
set gen_spice_dir "$fc_dir/spice/gen"

load p2s_4bit -silent

set W_ROW 158.40
set Y_R0  0.00
set Y_R1  20.80

# --- Continuous NWELL & Power Rails for Row 0 and Row 1 ---
paint_rect nwell -0.20 [expr {$Y_R0 + 1.90}] [expr {$W_ROW + 0.20}] [expr {$Y_R0 + 4.44}]
paint_rect met1  -1.20 [expr {$Y_R0 - 0.24}] $W_ROW                 [expr {$Y_R0 + 0.24}]
paint_rect met1   0.00 [expr {$Y_R0 + 3.76}] [expr {$W_ROW + 1.20}] [expr {$Y_R0 + 4.24}]

paint_rect nwell -0.20 [expr {$Y_R1 + 1.90}] [expr {$W_ROW + 0.20}] [expr {$Y_R1 + 4.44}]
paint_rect met1  -1.20 [expr {$Y_R1 - 0.24}] $W_ROW                 [expr {$Y_R1 + 0.24}]
paint_rect met1   0.00 [expr {$Y_R1 + 3.76}] [expr {$W_ROW + 1.20}] [expr {$Y_R1 + 4.24}]

# Left VGND vertical met1 power bus (-1.20..-0.60) & Right VPWR vertical met1 power bus (159.00..159.60)
paint_rect met1 -1.20              [expr {$Y_R0 - 0.24}] -0.60               [expr {$Y_R1 + 0.24}]
paint_rect met1 [expr {$W_ROW+0.60}] [expr {$Y_R0 + 3.76}] [expr {$W_ROW+1.20}] [expr {$Y_R1 + 4.24}]

# --- Row 0 Placement: 3x cmos_dffr + 12 control gates ---
place_subcell cmos_dffr  u_dff_act   0.00   $Y_R0
place_subcell cmos_dffr  u_dff_cnt0 28.40   $Y_R0
place_subcell cmos_dffr  u_dff_cnt1 56.80   $Y_R0

set gx_cnt_eq3_n  86.00
set gx_cnt_eq3    90.40
set gx_done_n     94.00
set gx_done       98.40
set gx_ready     102.00
set gx_do_load_n 106.40
set gx_do_load   110.80
set gx_load_n    114.40
set gx_active_d  118.00
set gx_cnt0_d    122.40
set gx_cnt_zero  126.80
set gx_cnt1_d    131.20

place_subcell cmos_nand2 u_cnt_eq3_n $gx_cnt_eq3_n $Y_R0
place_subcell cmos_inv   u_cnt_eq3   $gx_cnt_eq3   $Y_R0
place_subcell cmos_nand2 u_done_n    $gx_done_n    $Y_R0
place_subcell cmos_inv   u_done      $gx_done      $Y_R0
place_subcell cmos_nand2 u_ready     $gx_ready     $Y_R0
place_subcell cmos_nand2 u_do_load_n $gx_do_load_n $Y_R0
place_subcell cmos_inv   u_do_load   $gx_do_load   $Y_R0
place_subcell cmos_inv   u_load_n    $gx_load_n    $Y_R0
place_subcell cmos_nand2 u_active_d  $gx_active_d  $Y_R0
place_subcell cmos_nor2  u_cnt0_d    $gx_cnt0_d    $Y_R0
place_subcell cmos_nor2  u_cnt_zero  $gx_cnt_zero  $Y_R0
place_subcell cmos_nor2  u_cnt1_d    $gx_cnt1_d    $Y_R0

# --- Row 1 Placement: 4x bitslice_1bit (u_bs3..u_bs0) ---
set bx3   0.00
set bx2  39.60
set bx1  79.20
set bx0 118.80

place_subcell bitslice_1bit u_bs3 $bx3 $Y_R1
place_subcell bitslice_1bit u_bs2 $bx2 $Y_R1
place_subcell bitslice_1bit u_bs1 $bx1 $Y_R1
place_subcell bitslice_1bit u_bs0 $bx0 $Y_R1

# Tie u_bs3.in0_i (met2 @ 3.58, Y_R1+1.48) cleanly to Row 1 VGND rail (met1 @ 3.58, Y_R1+0.00)
paint_rect met1 [expr {$bx3 + 3.58 - 0.15}] [expr {$Y_R1 - 0.15}] [expr {$bx3 + 3.58 + 0.15}] [expr {$Y_R1 + 1.48 + 0.15}]
draw_via1_m2 [expr {$bx3 + 3.58}] [expr {$Y_R1 + 1.48}]

# Helper procs for pin coordinates (ensuring >= 0.84 um X spacing on all met3 stems)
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

# --- 19-Track Met2 Channel Routing (y = 4.80 .. 19.20, pitch = 0.80 um) ---
# Row 0 stems stay within y = 0..18.40; Row 1 clk/rst_n route above Row 1 (y=25.60/26.40)
# and bridge down cleanly in empty right-side corridor (x=145.0/147.0) -> ZERO stem crossings!

# Track  0 ( 4.80): clk (Row 0 DFFs + bridge to Row 1 top clk rail @ y=25.60 via x=143.0)
route_channel_net  4.80 [list [dff_clk 0.00 $Y_R0] [dff_clk 28.40 $Y_R0] [dff_clk 56.80 $Y_R0] \
                              [list m2 143.00 25.60 143.00]]
route_channel_net 25.60 [list [bs_clk $bx3 $Y_R1] [bs_clk $bx2 $Y_R1] [bs_clk $bx1 $Y_R1] [bs_clk $bx0 $Y_R1] \
                              [list m2 143.00 25.60 143.00]]

# Track  1 ( 5.60): rst_n (Row 0 DFFs + bridge to Row 1 top rst_n rail @ y=26.40 via x=144.6)
route_channel_net  5.60 [list [dff_rst 0.00 $Y_R0] [dff_rst 28.40 $Y_R0] [dff_rst 56.80 $Y_R0] \
                              [list m2 144.60 26.40 144.60]]
route_channel_net 26.40 [list [bs_rst $bx3 $Y_R1] [bs_rst $bx2 $Y_R1] [bs_rst $bx1 $Y_R1] [bs_rst $bx0 $Y_R1] \
                              [list m2 144.60 26.40 144.60]]
# Track  2 ( 6.40): load_i
route_channel_net  6.40 [list [g2_a $gx_do_load_n $Y_R0] [inv_a $gx_load_n $Y_R0]]
# Track  3 ( 7.20): load_n
route_channel_net  7.20 [list [inv_y $gx_load_n $Y_R0] [g2_a $gx_active_d $Y_R0]]
# Track  4 ( 8.00): active_q / serial_valid_o
route_channel_net  8.00 [list [dff_q 0.00 $Y_R0] [g2_a $gx_done_n $Y_R0] [g2_a $gx_ready $Y_R0]]
# Track  5 ( 8.80): active_d
route_channel_net  8.80 [list [g2_y $gx_active_d $Y_R0] [dff_d 0.00 $Y_R0]]
# Track  6 ( 9.60): cnt0_q
route_channel_net  9.60 [list [dff_q 28.40 $Y_R0] [g2_b $gx_cnt_eq3_n $Y_R0] [g2_b $gx_cnt0_d $Y_R0] [g2_b $gx_cnt_zero $Y_R0]]
# Track  7 (10.40): cnt0_d
route_channel_net 10.40 [list [g2_y $gx_cnt0_d $Y_R0] [dff_d 28.40 $Y_R0]]
# Track  8 (11.20): cnt1_q
route_channel_net 11.20 [list [dff_q 56.80 $Y_R0] [g2_a $gx_cnt_eq3_n $Y_R0] [g2_a $gx_cnt_zero $Y_R0]]
# Track  9 (12.00): cnt1_d
route_channel_net 12.00 [list [g2_y $gx_cnt1_d $Y_R0] [dff_d 56.80 $Y_R0]]
# Track 10 (12.80): cnt_eq3_n
route_channel_net 12.80 [list [g2_y $gx_cnt_eq3_n $Y_R0] [inv_a $gx_cnt_eq3 $Y_R0] [g2_b $gx_ready $Y_R0]]
# Track 11 (13.60): cnt_eq3
route_channel_net 13.60 [list [inv_y $gx_cnt_eq3 $Y_R0] [g2_b $gx_done_n $Y_R0]]
# Track 12 (14.40): cnt_zero
route_channel_net 14.40 [list [g2_y $gx_cnt_zero $Y_R0] [g2_b $gx_cnt1_d $Y_R0]]
# Track 13 (15.20): ready_o
route_channel_net 15.20 [list [g2_y $gx_ready $Y_R0] [g2_b $gx_do_load_n $Y_R0] [g2_b $gx_active_d $Y_R0] \
                              [g2_a $gx_cnt0_d $Y_R0] [g2_a $gx_cnt1_d $Y_R0]]
# Track 14 (16.00): done_n
route_channel_net 16.00 [list [g2_y $gx_done_n $Y_R0] [inv_a $gx_done $Y_R0]]
# Track 15 (16.80): done_o
route_channel_net 16.80 [list [inv_y $gx_done $Y_R0]]
# Track 16 (17.60): do_load_n
route_channel_net 17.60 [list [g2_y $gx_do_load_n $Y_R0] [inv_a $gx_do_load $Y_R0]]
# Track 17 (18.40): do_load
route_channel_net 18.40 [list [inv_y $gx_do_load $Y_R0] [bs_sel $bx3 $Y_R1] [bs_sel $bx2 $Y_R1] [bs_sel $bx1 $Y_R1] [bs_sel $bx0 $Y_R1]]
# Track 18 (19.20): Non-overlapping shift-chain links q3 -> bs2.in0, q2 -> bs1.in0, q1 -> bs0.in0, and serial_o (bs0.q_o)
route_channel_net 19.20 [list [bs_q $bx3 $Y_R1] [bs_in0 $bx2 $Y_R1]]
route_channel_net 19.20 [list [bs_q $bx2 $Y_R1] [bs_in0 $bx1 $Y_R1]]
route_channel_net 19.20 [list [bs_q $bx1 $Y_R1] [bs_in0 $bx0 $Y_R1]]
route_channel_net 19.20 [list [bs_q $bx0 $Y_R1]]

# Top-level met2 landing pads for p_data_i[3:0] on Row 1 bitslice in1_i pins
foreach bx [list $bx3 $bx2 $bx1 $bx0] {
    set px [expr {$bx + 6.98}]
    set py [expr {$Y_R1 + 1.48}]
    paint_rect met2 [expr {$px - 0.20}] [expr {$py - 0.20}] [expr {$px + 0.20}] [expr {$py + 0.20}]
}

# --- Exposed Ports (exact Xschem pin order 1..13) ---
add_port clk            met2  1  0.64   4.65   1.04   4.95
add_port rst_n          met2  2 16.70   5.45  17.10   5.75
add_port load_i         met2  3 107.28  6.25 107.68   6.55
add_port {p_data_i[3]}  met2  4 [expr {$bx3+6.78}] [expr {$Y_R1+1.28}] [expr {$bx3+7.18}] [expr {$Y_R1+1.68}]
add_port {p_data_i[2]}  met2  5 [expr {$bx2+6.78}] [expr {$Y_R1+1.28}] [expr {$bx2+7.18}] [expr {$Y_R1+1.68}]
add_port {p_data_i[1]}  met2  6 [expr {$bx1+6.78}] [expr {$Y_R1+1.28}] [expr {$bx1+7.18}] [expr {$Y_R1+1.68}]
add_port {p_data_i[0]}  met2  7 [expr {$bx0+6.78}] [expr {$Y_R1+1.28}] [expr {$bx0+7.18}] [expr {$Y_R1+1.68}]
add_port ready_o        met2  8 104.70 15.05 105.10  15.35
add_port serial_valid_o met2  9  27.60  7.85  28.00   8.15
add_port serial_o       met2 10 157.60 19.05 158.00  19.35
add_port done_o         met2 11 100.00 16.65 100.40  16.95
add_port VPWR           met1 12 [expr {$W_ROW+0.65}] [expr {$Y_R0+4.00}] [expr {$W_ROW+1.15}] [expr {$Y_R1+4.00}]
add_port VGND           met1 13 -1.15               [expr {$Y_R0+0.00}] -0.65               [expr {$Y_R1+0.00}]

verify_and_export_cell p2s_4bit $mag_dir $out_dir $gen_spice_dir
quit -noprompt
