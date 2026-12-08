v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
C {devices/ipin.sym} 0 -520 0 0 {name=p1 lab=clk}
C {devices/ipin.sym} 0 -480 0 0 {name=p2 lab=rst_n}
C {devices/ipin.sym} 0 -440 0 0 {name=p3 lab=load_i}
C {devices/ipin.sym} 0 -400 0 0 {name=p4 lab=p_data_i[3]}
C {devices/ipin.sym} 0 -360 0 0 {name=p5 lab=p_data_i[2]}
C {devices/ipin.sym} 0 -320 0 0 {name=p6 lab=p_data_i[1]}
C {devices/ipin.sym} 0 -280 0 0 {name=p7 lab=p_data_i[0]}
C {devices/opin.sym} 0 -240 0 0 {name=p8 lab=ready_o}
C {devices/opin.sym} 0 -200 0 0 {name=p9 lab=serial_valid_o}
C {devices/opin.sym} 0 -160 0 0 {name=p10 lab=serial_o}
C {devices/opin.sym} 0 -120 0 0 {name=p11 lab=done_o}
C {devices/iopin.sym} 0 -80 0 0 {name=p12 lab=VPWR}
C {devices/iopin.sym} 0 -40 0 0 {name=p13 lab=VGND}
C {cmos_nand2.sym} 240 -520 0 0 {name=x_cnt_eq3_n}
C {devices/lab_pin.sym} 200 -530 0 0 {name=l1 lab=cnt1_q}
C {devices/lab_pin.sym} 200 -510 0 0 {name=l2 lab=cnt0_q}
C {devices/lab_pin.sym} 280 -520 0 0 {name=l3 lab=cnt_eq3_n}
C {devices/lab_pin.sym} 240 -550 0 0 {name=l4 lab=VPWR}
C {devices/lab_pin.sym} 240 -490 0 0 {name=l5 lab=VGND}
C {cmos_inv.sym} 420 -520 0 0 {name=x_cnt_eq3}
C {devices/lab_pin.sym} 380 -520 0 0 {name=l6 lab=cnt_eq3_n}
C {devices/lab_pin.sym} 460 -520 0 0 {name=l7 lab=cnt_eq3}
C {devices/lab_pin.sym} 420 -550 0 0 {name=l8 lab=VPWR}
C {devices/lab_pin.sym} 420 -490 0 0 {name=l9 lab=VGND}
C {cmos_nand2.sym} 600 -520 0 0 {name=x_done_n}
C {devices/lab_pin.sym} 560 -530 0 0 {name=l10 lab=serial_valid_o}
C {devices/lab_pin.sym} 560 -510 0 0 {name=l11 lab=cnt_eq3}
C {devices/lab_pin.sym} 640 -520 0 0 {name=l12 lab=done_n}
C {devices/lab_pin.sym} 600 -550 0 0 {name=l13 lab=VPWR}
C {devices/lab_pin.sym} 600 -490 0 0 {name=l14 lab=VGND}
C {cmos_inv.sym} 780 -520 0 0 {name=x_done}
C {devices/lab_pin.sym} 740 -520 0 0 {name=l15 lab=done_n}
C {devices/lab_pin.sym} 820 -520 0 0 {name=l16 lab=done_o}
C {devices/lab_pin.sym} 780 -550 0 0 {name=l17 lab=VPWR}
C {devices/lab_pin.sym} 780 -490 0 0 {name=l18 lab=VGND}
C {cmos_nand2.sym} 240 -400 0 0 {name=x_ready}
C {devices/lab_pin.sym} 200 -410 0 0 {name=l19 lab=serial_valid_o}
C {devices/lab_pin.sym} 200 -390 0 0 {name=l20 lab=cnt_eq3_n}
C {devices/lab_pin.sym} 280 -400 0 0 {name=l21 lab=ready_o}
C {devices/lab_pin.sym} 240 -430 0 0 {name=l22 lab=VPWR}
C {devices/lab_pin.sym} 240 -370 0 0 {name=l23 lab=VGND}
C {cmos_nand2.sym} 420 -400 0 0 {name=x_do_load_n}
C {devices/lab_pin.sym} 380 -410 0 0 {name=l24 lab=load_i}
C {devices/lab_pin.sym} 380 -390 0 0 {name=l25 lab=ready_o}
C {devices/lab_pin.sym} 460 -400 0 0 {name=l26 lab=do_load_n}
C {devices/lab_pin.sym} 420 -430 0 0 {name=l27 lab=VPWR}
C {devices/lab_pin.sym} 420 -370 0 0 {name=l28 lab=VGND}
C {cmos_inv.sym} 600 -400 0 0 {name=x_do_load}
C {devices/lab_pin.sym} 560 -400 0 0 {name=l29 lab=do_load_n}
C {devices/lab_pin.sym} 640 -400 0 0 {name=l30 lab=do_load}
C {devices/lab_pin.sym} 600 -430 0 0 {name=l31 lab=VPWR}
C {devices/lab_pin.sym} 600 -370 0 0 {name=l32 lab=VGND}
C {cmos_inv.sym} 780 -400 0 0 {name=x_load_n}
C {devices/lab_pin.sym} 740 -400 0 0 {name=l33 lab=load_i}
C {devices/lab_pin.sym} 820 -400 0 0 {name=l34 lab=load_n}
C {devices/lab_pin.sym} 780 -430 0 0 {name=l35 lab=VPWR}
C {devices/lab_pin.sym} 780 -370 0 0 {name=l36 lab=VGND}
C {cmos_nand2.sym} 240 -280 0 0 {name=x_active_d}
C {devices/lab_pin.sym} 200 -290 0 0 {name=l37 lab=load_n}
C {devices/lab_pin.sym} 200 -270 0 0 {name=l38 lab=ready_o}
C {devices/lab_pin.sym} 280 -280 0 0 {name=l39 lab=active_d}
C {devices/lab_pin.sym} 240 -310 0 0 {name=l40 lab=VPWR}
C {devices/lab_pin.sym} 240 -250 0 0 {name=l41 lab=VGND}
C {cmos_nor2.sym} 420 -280 0 0 {name=x_cnt0_d}
C {devices/lab_pin.sym} 380 -290 0 0 {name=l42 lab=ready_o}
C {devices/lab_pin.sym} 380 -270 0 0 {name=l43 lab=cnt0_q}
C {devices/lab_pin.sym} 460 -280 0 0 {name=l44 lab=cnt0_d}
C {devices/lab_pin.sym} 420 -310 0 0 {name=l45 lab=VPWR}
C {devices/lab_pin.sym} 420 -250 0 0 {name=l46 lab=VGND}
C {cmos_nor2.sym} 600 -280 0 0 {name=x_cnt_zero}
C {devices/lab_pin.sym} 560 -290 0 0 {name=l47 lab=cnt1_q}
C {devices/lab_pin.sym} 560 -270 0 0 {name=l48 lab=cnt0_q}
C {devices/lab_pin.sym} 640 -280 0 0 {name=l49 lab=cnt_zero}
C {devices/lab_pin.sym} 600 -310 0 0 {name=l50 lab=VPWR}
C {devices/lab_pin.sym} 600 -250 0 0 {name=l51 lab=VGND}
C {cmos_nor2.sym} 780 -280 0 0 {name=x_cnt1_d}
C {devices/lab_pin.sym} 740 -290 0 0 {name=l52 lab=ready_o}
C {devices/lab_pin.sym} 740 -270 0 0 {name=l53 lab=cnt_zero}
C {devices/lab_pin.sym} 820 -280 0 0 {name=l54 lab=cnt1_d}
C {devices/lab_pin.sym} 780 -310 0 0 {name=l55 lab=VPWR}
C {devices/lab_pin.sym} 780 -250 0 0 {name=l56 lab=VGND}
C {cmos_dffr.sym} 240 -140 0 0 {name=x_dff_act}
C {devices/lab_pin.sym} 200 -130 0 0 {name=l57 lab=clk}
C {devices/lab_pin.sym} 240 -100 0 0 {name=l58 lab=rst_n}
C {devices/lab_pin.sym} 200 -150 0 0 {name=l59 lab=active_d}
C {devices/lab_pin.sym} 280 -140 0 0 {name=l60 lab=serial_valid_o}
C {devices/lab_pin.sym} 230 -180 0 0 {name=l61 lab=VPWR}
C {devices/lab_pin.sym} 250 -180 0 0 {name=l62 lab=VGND}
C {cmos_dffr.sym} 420 -140 0 0 {name=x_dff_cnt0}
C {devices/lab_pin.sym} 380 -130 0 0 {name=l63 lab=clk}
C {devices/lab_pin.sym} 420 -100 0 0 {name=l64 lab=rst_n}
C {devices/lab_pin.sym} 380 -150 0 0 {name=l65 lab=cnt0_d}
C {devices/lab_pin.sym} 460 -140 0 0 {name=l66 lab=cnt0_q}
C {devices/lab_pin.sym} 410 -180 0 0 {name=l67 lab=VPWR}
C {devices/lab_pin.sym} 430 -180 0 0 {name=l68 lab=VGND}
C {cmos_dffr.sym} 600 -140 0 0 {name=x_dff_cnt1}
C {devices/lab_pin.sym} 560 -130 0 0 {name=l69 lab=clk}
C {devices/lab_pin.sym} 600 -100 0 0 {name=l70 lab=rst_n}
C {devices/lab_pin.sym} 560 -150 0 0 {name=l71 lab=cnt1_d}
C {devices/lab_pin.sym} 640 -140 0 0 {name=l72 lab=cnt1_q}
C {devices/lab_pin.sym} 590 -180 0 0 {name=l73 lab=VPWR}
C {devices/lab_pin.sym} 610 -180 0 0 {name=l74 lab=VGND}
C {bitslice_1bit.sym} 240 40 0 0 {name=x_bs3}
C {devices/lab_pin.sym} 190 60 0 0 {name=l75 lab=clk}
C {devices/lab_pin.sym} 190 75 0 0 {name=l76 lab=rst_n}
C {devices/lab_pin.sym} 190 45 0 0 {name=l77 lab=do_load}
C {devices/lab_pin.sym} 190 15 0 0 {name=l78 lab=VGND}
C {devices/lab_pin.sym} 190 30 0 0 {name=l79 lab=p_data_i[3]}
C {devices/lab_pin.sym} 290 40 0 0 {name=l80 lab=q3}
C {devices/lab_pin.sym} 230 -10 0 0 {name=l81 lab=VPWR}
C {devices/lab_pin.sym} 250 -10 0 0 {name=l82 lab=VGND}
C {bitslice_1bit.sym} 440 40 0 0 {name=x_bs2}
C {devices/lab_pin.sym} 390 60 0 0 {name=l83 lab=clk}
C {devices/lab_pin.sym} 390 75 0 0 {name=l84 lab=rst_n}
C {devices/lab_pin.sym} 390 45 0 0 {name=l85 lab=do_load}
C {devices/lab_pin.sym} 390 15 0 0 {name=l86 lab=q3}
C {devices/lab_pin.sym} 390 30 0 0 {name=l87 lab=p_data_i[2]}
C {devices/lab_pin.sym} 490 40 0 0 {name=l88 lab=q2}
C {devices/lab_pin.sym} 430 -10 0 0 {name=l89 lab=VPWR}
C {devices/lab_pin.sym} 450 -10 0 0 {name=l90 lab=VGND}
C {bitslice_1bit.sym} 640 40 0 0 {name=x_bs1}
C {devices/lab_pin.sym} 590 60 0 0 {name=l91 lab=clk}
C {devices/lab_pin.sym} 590 75 0 0 {name=l92 lab=rst_n}
C {devices/lab_pin.sym} 590 45 0 0 {name=l93 lab=do_load}
C {devices/lab_pin.sym} 590 15 0 0 {name=l94 lab=q2}
C {devices/lab_pin.sym} 590 30 0 0 {name=l95 lab=p_data_i[1]}
C {devices/lab_pin.sym} 690 40 0 0 {name=l96 lab=q1}
C {devices/lab_pin.sym} 630 -10 0 0 {name=l97 lab=VPWR}
C {devices/lab_pin.sym} 650 -10 0 0 {name=l98 lab=VGND}
C {bitslice_1bit.sym} 840 40 0 0 {name=x_bs0}
C {devices/lab_pin.sym} 790 60 0 0 {name=l99 lab=clk}
C {devices/lab_pin.sym} 790 75 0 0 {name=l100 lab=rst_n}
C {devices/lab_pin.sym} 790 45 0 0 {name=l101 lab=do_load}
C {devices/lab_pin.sym} 790 15 0 0 {name=l102 lab=q1}
C {devices/lab_pin.sym} 790 30 0 0 {name=l103 lab=p_data_i[0]}
C {devices/lab_pin.sym} 890 40 0 0 {name=l104 lab=serial_o}
C {devices/lab_pin.sym} 830 -10 0 0 {name=l105 lab=VPWR}
C {devices/lab_pin.sym} 850 -10 0 0 {name=l106 lab=VGND}
