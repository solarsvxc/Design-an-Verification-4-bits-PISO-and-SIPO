# Generate DRC/LVS-clean full-custom converter_top macro (SkyWater 130nm, 714 MOSFETs)
# Floorplan (compact core, W = 158.40 um + power straps, H ~ 83 um):
#   Bottom (y =  0.00): u_p2s    (p2s_4bit, 284 FETs)
#   Middle (y = 32.00): u_mux_sv (cmos_mux2 @ x=10.00) + u_mux_sd (cmos_mux2 @ x=24.00) (24 FETs)
#   Top    (y = 44.00): u_s2p    (s2p_4bit, 406 FETs)
# Inter-block routing uses met2/met3 in the middle channels plus collision-free met4 bridges over macros.

set script_dir [file dirname [file normalize [info script]]]
source "$script_dir/magic_common.tcl"

set fc_dir [file normalize "$script_dir/.."]
set mag_dir "$fc_dir/magic"
set out_dir "$fc_dir/results"
set gen_spice_dir "$fc_dir/spice/gen"

load converter_top -silent

set W_ROW  158.40
set Y_P2S    0.00
set Y_MUX   32.00
set X_MSV   10.00
set X_MSD   24.00
set Y_S2P   44.00

# --- Place Macro Subcells ---
place_subcell p2s_4bit  u_p2s    0.00   $Y_P2S
place_subcell cmos_mux2 u_mux_sv $X_MSV $Y_MUX
place_subcell cmos_mux2 u_mux_sd $X_MSD $Y_MUX
place_subcell s2p_4bit  u_s2p    0.00   $Y_S2P

# --- Global Power/Ground Rails & Continuous Middle-Row Nwell ---
# Continuous nwell bridging u_mux_sv and u_mux_sd (eliminates narrow-gap well spacing)
paint_rect nwell [expr {$X_MSV - 0.20}] [expr {$Y_MUX + 1.90}] [expr {$X_MSD + 11.40}] [expr {$Y_MUX + 4.44}]

# Middle-row VGND (met1 @ y=32.00 -> left bus) and VPWR (met1 @ y=36.00 -> right bus)
paint_rect met1 -1.20 [expr {$Y_MUX - 0.24}] [expr {$X_MSD + 11.20}] [expr {$Y_MUX + 0.24}]
paint_rect met1 $X_MSV [expr {$Y_MUX + 3.76}] [expr {$W_ROW + 1.20}] [expr {$Y_MUX + 4.24}]

# Continuous vertical VGND (left) and VPWR (right) met1 buses tying u_p2s + MUXes + u_s2p
paint_rect met1 -1.20 -0.24 -0.60 [expr {$Y_S2P + 33.04}]
paint_rect met1 [expr {$W_ROW + 0.60}] 3.76 [expr {$W_ROW + 1.20}] [expr {$Y_S2P + 37.04}]

# --- Inter-Block Signal Routing ---
# 1) Global clk & rst_n: straight met3 vertical spines at x=143.00 and x=144.60
#    (directly tying u_p2s top bridges to u_s2p bottom bridges through empty corridor)
paint_rect met3 142.85 25.60 143.15 [expr {$Y_S2P + 4.80}]
paint_rect met3 144.45 26.40 144.75 [expr {$Y_S2P + 5.60}]

# 2) loopback_en_i -> u_mux_sv.S (10.84, 34.83) & u_mux_sd.S (24.84, 34.83) on track y=37.60
route_channel_net 37.60 [list [list m2 [expr {$X_MSV + 0.84}] [expr {$Y_MUX + 2.83}] [expr {$X_MSV + 0.84}]] \
                              [list m2 [expr {$X_MSD + 0.84}] [expr {$Y_MUX + 2.83}] [expr {$X_MSD + 0.84}]]]

# 3) tx_serial_valid_o: u_p2s.serial_valid_o (27.80, 8.00) -> met4 up to y=28.80 -> u_mux_sv.D1 (16.98, 33.48)
draw_via3_m4 27.80 8.00
paint_rect met4 27.65 8.00 27.95 28.80
draw_via3_m4 27.80 28.80
route_channel_net 28.80 [list [list m2 [expr {$X_MSV + 6.98}] [expr {$Y_MUX + 1.48}] [expr {$X_MSV + 6.98}]] \
                              [list m2 27.80 28.80 27.80]]

# 4) tx_serial_o: u_p2s.serial_o (157.80, 19.20) -> met4 up to y=29.60 -> u_mux_sd.D1 (30.98, 33.48)
draw_via3_m4 157.80 19.20
paint_rect met4 157.65 19.20 157.95 29.60
draw_via3_m4 157.80 29.60
route_channel_net 29.60 [list [list m2 [expr {$X_MSD + 6.98}] [expr {$Y_MUX + 1.48}] [expr {$X_MSD + 6.98}]] \
                              [list m2 157.80 29.60 157.80]]

# 5) s2p_serial_valid: u_mux_sv.Y (20.60, 33.93) -> track y=38.40 -> met4 up to u_s2p.serial_valid_i (0.84, 63.20)
route_channel_net 38.40 [list [list m2 [expr {$X_MSV + 10.60}] [expr {$Y_MUX + 1.93}] [expr {$X_MSV + 10.60}]] \
                              [list m2 0.84 38.40 0.84]]
draw_via3_m4 0.84 38.40
paint_rect met4 0.69 38.40 0.99 [expr {$Y_S2P + 19.20}]
draw_via3_m4 0.84 [expr {$Y_S2P + 19.20}]

# 6) s2p_serial_data: u_mux_sd.Y (34.60, 33.93) -> track y=39.20 -> met4 up to u_s2p.serial_i (6.98, 71.20)
route_channel_net 39.20 [list [list m2 [expr {$X_MSD + 10.60}] [expr {$Y_MUX + 1.93}] [expr {$X_MSD + 10.60}]] \
                              [list m2 6.98 39.20 6.98]]
draw_via3_m4 6.98 39.20
paint_rect met4 6.83 39.20 7.13 [expr {$Y_S2P + 27.20}]
draw_via3_m4 6.98 [expr {$Y_S2P + 27.20}]

# --- Top-Level Port Pads on Exposed Macro Pins (ensures local met2 geometry for Magic port extraction) ---
# p2s_4bit inputs/outputs on met2
foreach pt {
    {  0.84  4.80} { 16.90  5.60} {107.48  6.40}
    {  6.98 22.28} { 46.58 22.28} { 86.18 22.28} {125.78 22.28}
    {104.90 15.20} { 27.80  8.00} {157.80 19.20} {100.20 16.80}
} {
    lassign $pt px py
    paint_rect met2 [expr {$px - 0.15}] [expr {$py - 0.15}] [expr {$px + 0.15}] [expr {$py + 0.15}]
}
# s2p_4bit outputs on met2
foreach pt [list \
    [list  84.60 [expr {$Y_S2P + 18.40}]] \
    [list  39.00 [expr {$Y_S2P + 31.20}]] \
    [list  78.60 [expr {$Y_S2P + 31.20}]] \
    [list 118.20 [expr {$Y_S2P + 31.20}]] \
    [list 157.80 [expr {$Y_S2P + 31.20}]]] {
    lassign $pt px py
    paint_rect met2 [expr {$px - 0.15}] [expr {$py - 0.15}] [expr {$px + 0.15}] [expr {$py + 0.15}]
}
# MUX external D0 pins (compact 0.20x0.20 met2 pad matching cmos_mux2 TY2 pitch)
paint_rect met2 [expr {$X_MSV + 3.48}] [expr {$Y_MUX + 1.38}] [expr {$X_MSV + 3.68}] [expr {$Y_MUX + 1.58}]
paint_rect met2 [expr {$X_MSD + 3.48}] [expr {$Y_MUX + 1.38}] [expr {$X_MSD + 3.68}] [expr {$Y_MUX + 1.58}]

# --- Exposed Ports (exact Xschem pin order 1..21) ---
add_port clk                met2  1   0.69   4.65   0.99   4.95
add_port rst_n              met2  2  16.75   5.45  17.05   5.75
add_port loopback_en_i      met2  3  10.69  37.45  10.99  37.75
add_port tx_load_i          met2  4 107.33   6.25 107.63   6.55
add_port {tx_p_data_i[3]}   met2  5   6.83  22.13   7.13  22.43
add_port {tx_p_data_i[2]}   met2  6  46.43  22.13  46.73  22.43
add_port {tx_p_data_i[1]}   met2  7  86.03  22.13  86.33  22.43
add_port {tx_p_data_i[0]}   met2  8 125.63  22.13 125.93  22.43
add_port tx_ready_o         met2  9 104.75  15.05 105.05  15.35
add_port tx_serial_valid_o  met2 10  27.65   7.85  27.95   8.15
add_port tx_serial_o        met2 11 157.65  19.05 157.95  19.35
add_port tx_done_o          met2 12 100.05  16.65 100.35  16.95
add_port rx_serial_valid_i  met2 13 [expr {$X_MSV + 3.48}] [expr {$Y_MUX + 1.38}] [expr {$X_MSV + 3.68}] [expr {$Y_MUX + 1.58}]
add_port rx_serial_i        met2 14 [expr {$X_MSD + 3.48}] [expr {$Y_MUX + 1.38}] [expr {$X_MSD + 3.68}] [expr {$Y_MUX + 1.58}]
add_port rx_data_ready_o    met2 15  84.45 [expr {$Y_S2P + 18.25}]  84.75 [expr {$Y_S2P + 18.55}]
add_port {rx_p_data_o[3]}   met2 16  38.85 [expr {$Y_S2P + 31.05}]  39.15 [expr {$Y_S2P + 31.35}]
add_port {rx_p_data_o[2]}   met2 17  78.45 [expr {$Y_S2P + 31.05}]  78.75 [expr {$Y_S2P + 31.35}]
add_port {rx_p_data_o[1]}   met2 18 118.05 [expr {$Y_S2P + 31.05}] 118.35 [expr {$Y_S2P + 31.35}]
add_port {rx_p_data_o[0]}   met2 19 157.65 [expr {$Y_S2P + 31.05}] 157.95 [expr {$Y_S2P + 31.35}]
add_port VPWR               met1 20 [expr {$W_ROW + 0.65}]  4.00 [expr {$W_ROW + 1.15}] [expr {$Y_S2P + 36.80}]
add_port VGND               met1 21 -1.15                   0.00 -0.65                  [expr {$Y_S2P + 32.80}]

verify_and_export_cell converter_top $mag_dir $out_dir $gen_spice_dir
quit -noprompt
