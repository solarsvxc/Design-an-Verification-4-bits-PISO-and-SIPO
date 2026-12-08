v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
C {devices/ipin.sym} 0 -520 0 0 {name=p1 lab=clk}
C {devices/ipin.sym} 0 -480 0 0 {name=p2 lab=rst_n}
C {devices/ipin.sym} 0 -440 0 0 {name=p3 lab=loopback_en_i}
C {devices/ipin.sym} 0 -400 0 0 {name=p4 lab=tx_load_i}
C {devices/ipin.sym} 0 -360 0 0 {name=p5 lab=tx_p_data_i[3]}
C {devices/ipin.sym} 0 -320 0 0 {name=p6 lab=tx_p_data_i[2]}
C {devices/ipin.sym} 0 -280 0 0 {name=p7 lab=tx_p_data_i[1]}
C {devices/ipin.sym} 0 -240 0 0 {name=p8 lab=tx_p_data_i[0]}
C {devices/opin.sym} 0 -200 0 0 {name=p9 lab=tx_ready_o}
C {devices/opin.sym} 0 -160 0 0 {name=p10 lab=tx_serial_valid_o}
C {devices/opin.sym} 0 -120 0 0 {name=p11 lab=tx_serial_o}
C {devices/opin.sym} 0 -80 0 0 {name=p12 lab=tx_done_o}
C {devices/ipin.sym} 0 -40 0 0 {name=p13 lab=rx_serial_valid_i}
C {devices/ipin.sym} 0 0 0 0 {name=p14 lab=rx_serial_i}
C {devices/opin.sym} 0 40 0 0 {name=p15 lab=rx_data_ready_o}
C {devices/opin.sym} 0 80 0 0 {name=p16 lab=rx_p_data_o[3]}
C {devices/opin.sym} 0 120 0 0 {name=p17 lab=rx_p_data_o[2]}
C {devices/opin.sym} 0 160 0 0 {name=p18 lab=rx_p_data_o[1]}
C {devices/opin.sym} 0 200 0 0 {name=p19 lab=rx_p_data_o[0]}
C {devices/iopin.sym} 0 240 0 0 {name=p20 lab=VPWR}
C {devices/iopin.sym} 0 280 0 0 {name=p21 lab=VGND}
C {p2s_4bit.sym} 240 0 0 0 {name=x_p2s}
C {devices/lab_pin.sym} 170 -60 0 0 {name=l1 lab=clk}
C {devices/lab_pin.sym} 170 -40 0 0 {name=l2 lab=rst_n}
C {devices/lab_pin.sym} 170 -20 0 0 {name=l3 lab=tx_load_i}
C {devices/lab_pin.sym} 170 0 0 0 {name=l4 lab=tx_p_data_i[3]}
C {devices/lab_pin.sym} 170 20 0 0 {name=l5 lab=tx_p_data_i[2]}
C {devices/lab_pin.sym} 170 40 0 0 {name=l6 lab=tx_p_data_i[1]}
C {devices/lab_pin.sym} 170 60 0 0 {name=l7 lab=tx_p_data_i[0]}
C {devices/lab_pin.sym} 310 -40 0 0 {name=l8 lab=tx_ready_o}
C {devices/lab_pin.sym} 310 -10 0 0 {name=l9 lab=tx_serial_valid_o}
C {devices/lab_pin.sym} 310 20 0 0 {name=l10 lab=tx_serial_o}
C {devices/lab_pin.sym} 310 50 0 0 {name=l11 lab=tx_done_o}
C {devices/lab_pin.sym} 230 -100 0 0 {name=l12 lab=VPWR}
C {devices/lab_pin.sym} 250 -100 0 0 {name=l13 lab=VGND}
C {cmos_mux2.sym} 480 -60 0 0 {name=x_mux_sv}
C {devices/lab_pin.sym} 440 -70 0 0 {name=l14 lab=rx_serial_valid_i}
C {devices/lab_pin.sym} 440 -50 0 0 {name=l15 lab=tx_serial_valid_o}
C {devices/lab_pin.sym} 480 -30 0 0 {name=l16 lab=loopback_en_i}
C {devices/lab_pin.sym} 520 -60 0 0 {name=l17 lab=s2p_serial_valid}
C {devices/lab_pin.sym} 470 -90 0 0 {name=l18 lab=VPWR}
C {devices/lab_pin.sym} 490 -90 0 0 {name=l19 lab=VGND}
C {cmos_mux2.sym} 480 60 0 0 {name=x_mux_sd}
C {devices/lab_pin.sym} 440 50 0 0 {name=l20 lab=rx_serial_i}
C {devices/lab_pin.sym} 440 70 0 0 {name=l21 lab=tx_serial_o}
C {devices/lab_pin.sym} 480 90 0 0 {name=l22 lab=loopback_en_i}
C {devices/lab_pin.sym} 520 60 0 0 {name=l23 lab=s2p_serial_data}
C {devices/lab_pin.sym} 470 30 0 0 {name=l24 lab=VPWR}
C {devices/lab_pin.sym} 490 30 0 0 {name=l25 lab=VGND}
C {s2p_4bit.sym} 720 0 0 0 {name=x_s2p}
C {devices/lab_pin.sym} 650 -50 0 0 {name=l26 lab=clk}
C {devices/lab_pin.sym} 650 -20 0 0 {name=l27 lab=rst_n}
C {devices/lab_pin.sym} 650 10 0 0 {name=l28 lab=s2p_serial_valid}
C {devices/lab_pin.sym} 650 40 0 0 {name=l29 lab=s2p_serial_data}
C {devices/lab_pin.sym} 790 -50 0 0 {name=l30 lab=rx_data_ready_o}
C {devices/lab_pin.sym} 790 -20 0 0 {name=l31 lab=rx_p_data_o[3]}
C {devices/lab_pin.sym} 790 10 0 0 {name=l32 lab=rx_p_data_o[2]}
C {devices/lab_pin.sym} 790 40 0 0 {name=l33 lab=rx_p_data_o[1]}
C {devices/lab_pin.sym} 790 70 0 0 {name=l34 lab=rx_p_data_o[0]}
C {devices/lab_pin.sym} 710 -100 0 0 {name=l35 lab=VPWR}
C {devices/lab_pin.sym} 730 -100 0 0 {name=l36 lab=VGND}
