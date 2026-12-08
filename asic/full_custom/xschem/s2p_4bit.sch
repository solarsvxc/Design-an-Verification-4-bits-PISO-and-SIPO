v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
C {devices/ipin.sym} 0 -520 0 0 {name=p1 lab=clk}
C {devices/ipin.sym} 0 -480 0 0 {name=p2 lab=rst_n}
C {devices/ipin.sym} 0 -440 0 0 {name=p3 lab=serial_valid_i}
C {devices/ipin.sym} 0 -400 0 0 {name=p4 lab=serial_i}
C {devices/opin.sym} 0 -360 0 0 {name=p5 lab=data_ready_o}
C {devices/opin.sym} 0 -320 0 0 {name=p6 lab=p_data_o[3]}
C {devices/opin.sym} 0 -280 0 0 {name=p7 lab=p_data_o[2]}
C {devices/opin.sym} 0 -240 0 0 {name=p8 lab=p_data_o[1]}
C {devices/opin.sym} 0 -200 0 0 {name=p9 lab=p_data_o[0]}
C {devices/iopin.sym} 0 -160 0 0 {name=p10 lab=VPWR}
C {devices/iopin.sym} 0 -120 0 0 {name=p11 lab=VGND}
C {cmos_inv.sym} 240 -520 0 0 {name=x_sv_n}
C {devices/lab_pin.sym} 200 -520 0 0 {name=l1 lab=serial_valid_i}
C {devices/lab_pin.sym} 280 -520 0 0 {name=l2 lab=sv_n}
C {devices/lab_pin.sym} 240 -550 0 0 {name=l3 lab=VPWR}
C {devices/lab_pin.sym} 240 -490 0 0 {name=l4 lab=VGND}
C {cmos_inv.sym} 420 -520 0 0 {name=x_cnt0_n}
C {devices/lab_pin.sym} 380 -520 0 0 {name=l5 lab=cnt0_q}
C {devices/lab_pin.sym} 460 -520 0 0 {name=l6 lab=cnt0_n}
C {devices/lab_pin.sym} 420 -550 0 0 {name=l7 lab=VPWR}
C {devices/lab_pin.sym} 420 -490 0 0 {name=l8 lab=VGND}
C {cmos_inv.sym} 600 -520 0 0 {name=x_cnt1_n}
C {devices/lab_pin.sym} 560 -520 0 0 {name=l9 lab=cnt1_q}
C {devices/lab_pin.sym} 640 -520 0 0 {name=l10 lab=cnt1_n}
C {devices/lab_pin.sym} 600 -550 0 0 {name=l11 lab=VPWR}
C {devices/lab_pin.sym} 600 -490 0 0 {name=l12 lab=VGND}
C {cmos_nand2.sym} 240 -400 0 0 {name=x_c0_t1}
C {devices/lab_pin.sym} 200 -410 0 0 {name=l13 lab=serial_valid_i}
C {devices/lab_pin.sym} 200 -390 0 0 {name=l14 lab=cnt0_n}
C {devices/lab_pin.sym} 280 -400 0 0 {name=l15 lab=c0_t1}
C {devices/lab_pin.sym} 240 -430 0 0 {name=l16 lab=VPWR}
C {devices/lab_pin.sym} 240 -370 0 0 {name=l17 lab=VGND}
C {cmos_nand2.sym} 420 -400 0 0 {name=x_c0_t2}
C {devices/lab_pin.sym} 380 -410 0 0 {name=l18 lab=sv_n}
C {devices/lab_pin.sym} 380 -390 0 0 {name=l19 lab=cnt0_q}
C {devices/lab_pin.sym} 460 -400 0 0 {name=l20 lab=c0_t2}
C {devices/lab_pin.sym} 420 -430 0 0 {name=l21 lab=VPWR}
C {devices/lab_pin.sym} 420 -370 0 0 {name=l22 lab=VGND}
C {cmos_nand2.sym} 600 -400 0 0 {name=x_cnt0_d}
C {devices/lab_pin.sym} 560 -410 0 0 {name=l23 lab=c0_t1}
C {devices/lab_pin.sym} 560 -390 0 0 {name=l24 lab=c0_t2}
C {devices/lab_pin.sym} 640 -400 0 0 {name=l25 lab=cnt0_d}
C {devices/lab_pin.sym} 600 -430 0 0 {name=l26 lab=VPWR}
C {devices/lab_pin.sym} 600 -370 0 0 {name=l27 lab=VGND}
C {cmos_nand2.sym} 780 -400 0 0 {name=x_inc1_n}
C {devices/lab_pin.sym} 740 -410 0 0 {name=l28 lab=serial_valid_i}
C {devices/lab_pin.sym} 740 -390 0 0 {name=l29 lab=cnt0_q}
C {devices/lab_pin.sym} 820 -400 0 0 {name=l30 lab=inc1_n}
C {devices/lab_pin.sym} 780 -430 0 0 {name=l31 lab=VPWR}
C {devices/lab_pin.sym} 780 -370 0 0 {name=l32 lab=VGND}
C {cmos_inv.sym} 240 -280 0 0 {name=x_inc1}
C {devices/lab_pin.sym} 200 -280 0 0 {name=l33 lab=inc1_n}
C {devices/lab_pin.sym} 280 -280 0 0 {name=l34 lab=inc1}
C {devices/lab_pin.sym} 240 -310 0 0 {name=l35 lab=VPWR}
C {devices/lab_pin.sym} 240 -250 0 0 {name=l36 lab=VGND}
C {cmos_nand2.sym} 420 -280 0 0 {name=x_c1_t1}
C {devices/lab_pin.sym} 380 -290 0 0 {name=l37 lab=inc1}
C {devices/lab_pin.sym} 380 -270 0 0 {name=l38 lab=cnt1_n}
C {devices/lab_pin.sym} 460 -280 0 0 {name=l39 lab=c1_t1}
C {devices/lab_pin.sym} 420 -310 0 0 {name=l40 lab=VPWR}
C {devices/lab_pin.sym} 420 -250 0 0 {name=l41 lab=VGND}
C {cmos_nand2.sym} 600 -280 0 0 {name=x_c1_t2}
C {devices/lab_pin.sym} 560 -290 0 0 {name=l42 lab=inc1_n}
C {devices/lab_pin.sym} 560 -270 0 0 {name=l43 lab=cnt1_q}
C {devices/lab_pin.sym} 640 -280 0 0 {name=l44 lab=c1_t2}
C {devices/lab_pin.sym} 600 -310 0 0 {name=l45 lab=VPWR}
C {devices/lab_pin.sym} 600 -250 0 0 {name=l46 lab=VGND}
C {cmos_nand2.sym} 780 -280 0 0 {name=x_cnt1_d}
C {devices/lab_pin.sym} 740 -290 0 0 {name=l47 lab=c1_t1}
C {devices/lab_pin.sym} 740 -270 0 0 {name=l48 lab=c1_t2}
C {devices/lab_pin.sym} 820 -280 0 0 {name=l49 lab=cnt1_d}
C {devices/lab_pin.sym} 780 -310 0 0 {name=l50 lab=VPWR}
C {devices/lab_pin.sym} 780 -250 0 0 {name=l51 lab=VGND}
C {cmos_nand2.sym} 960 -280 0 0 {name=x_drdy_n}
C {devices/lab_pin.sym} 920 -290 0 0 {name=l52 lab=inc1}
C {devices/lab_pin.sym} 920 -270 0 0 {name=l53 lab=cnt1_q}
C {devices/lab_pin.sym} 1000 -280 0 0 {name=l54 lab=drdy_n}
C {devices/lab_pin.sym} 960 -310 0 0 {name=l55 lab=VPWR}
C {devices/lab_pin.sym} 960 -250 0 0 {name=l56 lab=VGND}
C {cmos_inv.sym} 1140 -280 0 0 {name=x_drdy_d}
C {devices/lab_pin.sym} 1100 -280 0 0 {name=l57 lab=drdy_n}
C {devices/lab_pin.sym} 1180 -280 0 0 {name=l58 lab=drdy_d}
C {devices/lab_pin.sym} 1140 -310 0 0 {name=l59 lab=VPWR}
C {devices/lab_pin.sym} 1140 -250 0 0 {name=l60 lab=VGND}
C {cmos_dffr.sym} 240 -140 0 0 {name=x_dff_cnt0}
C {devices/lab_pin.sym} 200 -130 0 0 {name=l61 lab=clk}
C {devices/lab_pin.sym} 240 -100 0 0 {name=l62 lab=rst_n}
C {devices/lab_pin.sym} 200 -150 0 0 {name=l63 lab=cnt0_d}
C {devices/lab_pin.sym} 280 -140 0 0 {name=l64 lab=cnt0_q}
C {devices/lab_pin.sym} 230 -180 0 0 {name=l65 lab=VPWR}
C {devices/lab_pin.sym} 250 -180 0 0 {name=l66 lab=VGND}
C {cmos_dffr.sym} 420 -140 0 0 {name=x_dff_cnt1}
C {devices/lab_pin.sym} 380 -130 0 0 {name=l67 lab=clk}
C {devices/lab_pin.sym} 420 -100 0 0 {name=l68 lab=rst_n}
C {devices/lab_pin.sym} 380 -150 0 0 {name=l69 lab=cnt1_d}
C {devices/lab_pin.sym} 460 -140 0 0 {name=l70 lab=cnt1_q}
C {devices/lab_pin.sym} 410 -180 0 0 {name=l71 lab=VPWR}
C {devices/lab_pin.sym} 430 -180 0 0 {name=l72 lab=VGND}
C {cmos_dffr.sym} 600 -140 0 0 {name=x_dff_drdy}
C {devices/lab_pin.sym} 560 -130 0 0 {name=l73 lab=clk}
C {devices/lab_pin.sym} 600 -100 0 0 {name=l74 lab=rst_n}
C {devices/lab_pin.sym} 560 -150 0 0 {name=l75 lab=drdy_d}
C {devices/lab_pin.sym} 640 -140 0 0 {name=l76 lab=data_ready_o}
C {devices/lab_pin.sym} 590 -180 0 0 {name=l77 lab=VPWR}
C {devices/lab_pin.sym} 610 -180 0 0 {name=l78 lab=VGND}
C {bitslice_1bit.sym} 240 20 0 0 {name=x_sr2}
C {devices/lab_pin.sym} 190 40 0 0 {name=l79 lab=clk}
C {devices/lab_pin.sym} 190 55 0 0 {name=l80 lab=rst_n}
C {devices/lab_pin.sym} 190 25 0 0 {name=l81 lab=serial_valid_i}
C {devices/lab_pin.sym} 190 -5 0 0 {name=l82 lab=sr2}
C {devices/lab_pin.sym} 190 10 0 0 {name=l83 lab=serial_i}
C {devices/lab_pin.sym} 290 20 0 0 {name=l84 lab=sr2}
C {devices/lab_pin.sym} 230 -30 0 0 {name=l85 lab=VPWR}
C {devices/lab_pin.sym} 250 -30 0 0 {name=l86 lab=VGND}
C {bitslice_1bit.sym} 440 20 0 0 {name=x_sr1}
C {devices/lab_pin.sym} 390 40 0 0 {name=l87 lab=clk}
C {devices/lab_pin.sym} 390 55 0 0 {name=l88 lab=rst_n}
C {devices/lab_pin.sym} 390 25 0 0 {name=l89 lab=serial_valid_i}
C {devices/lab_pin.sym} 390 -5 0 0 {name=l90 lab=sr1}
C {devices/lab_pin.sym} 390 10 0 0 {name=l91 lab=sr2}
C {devices/lab_pin.sym} 490 20 0 0 {name=l92 lab=sr1}
C {devices/lab_pin.sym} 430 -30 0 0 {name=l93 lab=VPWR}
C {devices/lab_pin.sym} 450 -30 0 0 {name=l94 lab=VGND}
C {bitslice_1bit.sym} 640 20 0 0 {name=x_sr0}
C {devices/lab_pin.sym} 590 40 0 0 {name=l95 lab=clk}
C {devices/lab_pin.sym} 590 55 0 0 {name=l96 lab=rst_n}
C {devices/lab_pin.sym} 590 25 0 0 {name=l97 lab=serial_valid_i}
C {devices/lab_pin.sym} 590 -5 0 0 {name=l98 lab=sr0}
C {devices/lab_pin.sym} 590 10 0 0 {name=l99 lab=sr1}
C {devices/lab_pin.sym} 690 20 0 0 {name=l100 lab=sr0}
C {devices/lab_pin.sym} 630 -30 0 0 {name=l101 lab=VPWR}
C {devices/lab_pin.sym} 650 -30 0 0 {name=l102 lab=VGND}
C {bitslice_1bit.sym} 240 180 0 0 {name=x_pd3}
C {devices/lab_pin.sym} 190 200 0 0 {name=l103 lab=clk}
C {devices/lab_pin.sym} 190 215 0 0 {name=l104 lab=rst_n}
C {devices/lab_pin.sym} 190 185 0 0 {name=l105 lab=drdy_d}
C {devices/lab_pin.sym} 190 155 0 0 {name=l106 lab=p_data_o[3]}
C {devices/lab_pin.sym} 190 170 0 0 {name=l107 lab=serial_i}
C {devices/lab_pin.sym} 290 180 0 0 {name=l108 lab=p_data_o[3]}
C {devices/lab_pin.sym} 230 130 0 0 {name=l109 lab=VPWR}
C {devices/lab_pin.sym} 250 130 0 0 {name=l110 lab=VGND}
C {bitslice_1bit.sym} 440 180 0 0 {name=x_pd2}
C {devices/lab_pin.sym} 390 200 0 0 {name=l111 lab=clk}
C {devices/lab_pin.sym} 390 215 0 0 {name=l112 lab=rst_n}
C {devices/lab_pin.sym} 390 185 0 0 {name=l113 lab=drdy_d}
C {devices/lab_pin.sym} 390 155 0 0 {name=l114 lab=p_data_o[2]}
C {devices/lab_pin.sym} 390 170 0 0 {name=l115 lab=sr2}
C {devices/lab_pin.sym} 490 180 0 0 {name=l116 lab=p_data_o[2]}
C {devices/lab_pin.sym} 430 130 0 0 {name=l117 lab=VPWR}
C {devices/lab_pin.sym} 450 130 0 0 {name=l118 lab=VGND}
C {bitslice_1bit.sym} 640 180 0 0 {name=x_pd1}
C {devices/lab_pin.sym} 590 200 0 0 {name=l119 lab=clk}
C {devices/lab_pin.sym} 590 215 0 0 {name=l120 lab=rst_n}
C {devices/lab_pin.sym} 590 185 0 0 {name=l121 lab=drdy_d}
C {devices/lab_pin.sym} 590 155 0 0 {name=l122 lab=p_data_o[1]}
C {devices/lab_pin.sym} 590 170 0 0 {name=l123 lab=sr1}
C {devices/lab_pin.sym} 690 180 0 0 {name=l124 lab=p_data_o[1]}
C {devices/lab_pin.sym} 630 130 0 0 {name=l125 lab=VPWR}
C {devices/lab_pin.sym} 650 130 0 0 {name=l126 lab=VGND}
C {bitslice_1bit.sym} 840 180 0 0 {name=x_pd0}
C {devices/lab_pin.sym} 790 200 0 0 {name=l127 lab=clk}
C {devices/lab_pin.sym} 790 215 0 0 {name=l128 lab=rst_n}
C {devices/lab_pin.sym} 790 185 0 0 {name=l129 lab=drdy_d}
C {devices/lab_pin.sym} 790 155 0 0 {name=l130 lab=p_data_o[0]}
C {devices/lab_pin.sym} 790 170 0 0 {name=l131 lab=sr0}
C {devices/lab_pin.sym} 890 180 0 0 {name=l132 lab=p_data_o[0]}
C {devices/lab_pin.sym} 830 130 0 0 {name=l133 lab=VPWR}
C {devices/lab_pin.sym} 850 130 0 0 {name=l134 lab=VGND}
