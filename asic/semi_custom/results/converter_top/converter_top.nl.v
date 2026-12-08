module converter_top (clk,
    loopback_en_i,
    rst_n,
    rx_data_ready_o,
    rx_serial_i,
    rx_serial_valid_i,
    tx_done_o,
    tx_load_i,
    tx_ready_o,
    tx_serial_o,
    tx_serial_valid_o,
    rx_p_data_o,
    tx_p_data_i);
 input clk;
 input loopback_en_i;
 input rst_n;
 output rx_data_ready_o;
 input rx_serial_i;
 input rx_serial_valid_i;
 output tx_done_o;
 input tx_load_i;
 output tx_ready_o;
 output tx_serial_o;
 output tx_serial_valid_o;
 output [3:0] rx_p_data_o;
 input [3:0] tx_p_data_i;

 wire _000_;
 wire _001_;
 wire _002_;
 wire _003_;
 wire _004_;
 wire _005_;
 wire _006_;
 wire _007_;
 wire _008_;
 wire _009_;
 wire _010_;
 wire _011_;
 wire _012_;
 wire _013_;
 wire _014_;
 wire _015_;
 wire _016_;
 wire _017_;
 wire _018_;
 wire _019_;
 wire _020_;
 wire _021_;
 wire _022_;
 wire _023_;
 wire _024_;
 wire _025_;
 wire _026_;
 wire _027_;
 wire _028_;
 wire _029_;
 wire _030_;
 wire _031_;
 wire _032_;
 wire _033_;
 wire _034_;
 wire _035_;
 wire _036_;
 wire _037_;
 wire _038_;
 wire _039_;
 wire _040_;
 wire _041_;
 wire _042_;
 wire _043_;
 wire _044_;
 wire _045_;
 wire _046_;
 wire _047_;
 wire _048_;
 wire _049_;
 wire _050_;
 wire net1;
 wire net2;
 wire net10;
 wire net11;
 wire net12;
 wire net13;
 wire net14;
 wire net3;
 wire net4;
 wire net15;
 wire net5;
 wire net6;
 wire net7;
 wire net8;
 wire net9;
 wire net16;
 wire net17;
 wire net18;
 wire \u_p2s.bit_cnt_q[0] ;
 wire \u_p2s.bit_cnt_q[1] ;
 wire \u_p2s.shift_reg_q[1] ;
 wire \u_p2s.shift_reg_q[2] ;
 wire \u_p2s.shift_reg_q[3] ;
 wire \u_s2p.bit_cnt_q[0] ;
 wire \u_s2p.bit_cnt_q[1] ;
 wire \u_s2p.next_word[0] ;
 wire \u_s2p.next_word[1] ;
 wire \u_s2p.next_word[2] ;
 wire net19;
 wire net20;
 wire clknet_0_clk;
 wire clknet_1_0__leaf_clk;
 wire clknet_1_1__leaf_clk;
 wire net21;
 wire net22;
 wire net23;
 wire net24;
 wire net25;
 wire net26;
 wire net27;
 wire net28;

 sky130_fd_sc_hd__decap_4 FILLER_0_107 ();
 sky130_fd_sc_hd__fill_1 FILLER_0_111 ();
 sky130_fd_sc_hd__decap_12 FILLER_0_113 ();
 sky130_fd_sc_hd__fill_2 FILLER_0_125 ();
 sky130_fd_sc_hd__decap_8 FILLER_0_131 ();
 sky130_fd_sc_hd__fill_1 FILLER_0_139 ();
 sky130_fd_sc_hd__decap_12 FILLER_0_141 ();
 sky130_fd_sc_hd__decap_12 FILLER_0_15 ();
 sky130_fd_sc_hd__decap_4 FILLER_0_153 ();
 sky130_fd_sc_hd__fill_1 FILLER_0_27 ();
 sky130_fd_sc_hd__fill_1 FILLER_0_29 ();
 sky130_fd_sc_hd__decap_12 FILLER_0_3 ();
 sky130_fd_sc_hd__decap_6 FILLER_0_33 ();
 sky130_fd_sc_hd__decap_4 FILLER_0_47 ();
 sky130_fd_sc_hd__fill_1 FILLER_0_55 ();
 sky130_fd_sc_hd__decap_12 FILLER_0_57 ();
 sky130_fd_sc_hd__decap_6 FILLER_0_69 ();
 sky130_fd_sc_hd__fill_1 FILLER_0_83 ();
 sky130_fd_sc_hd__decap_6 FILLER_0_85 ();
 sky130_fd_sc_hd__decap_12 FILLER_0_95 ();
 sky130_fd_sc_hd__decap_12 FILLER_10_109 ();
 sky130_fd_sc_hd__decap_12 FILLER_10_121 ();
 sky130_fd_sc_hd__decap_6 FILLER_10_133 ();
 sky130_fd_sc_hd__fill_1 FILLER_10_139 ();
 sky130_fd_sc_hd__decap_12 FILLER_10_141 ();
 sky130_fd_sc_hd__decap_8 FILLER_10_15 ();
 sky130_fd_sc_hd__decap_4 FILLER_10_153 ();
 sky130_fd_sc_hd__decap_12 FILLER_10_29 ();
 sky130_fd_sc_hd__decap_12 FILLER_10_3 ();
 sky130_fd_sc_hd__decap_12 FILLER_10_41 ();
 sky130_fd_sc_hd__decap_8 FILLER_10_53 ();
 sky130_fd_sc_hd__decap_12 FILLER_10_70 ();
 sky130_fd_sc_hd__fill_2 FILLER_10_82 ();
 sky130_fd_sc_hd__decap_12 FILLER_10_85 ();
 sky130_fd_sc_hd__decap_12 FILLER_10_97 ();
 sky130_fd_sc_hd__decap_12 FILLER_11_113 ();
 sky130_fd_sc_hd__decap_12 FILLER_11_125 ();
 sky130_fd_sc_hd__decap_12 FILLER_11_137 ();
 sky130_fd_sc_hd__decap_8 FILLER_11_149 ();
 sky130_fd_sc_hd__decap_12 FILLER_11_15 ();
 sky130_fd_sc_hd__decap_4 FILLER_11_27 ();
 sky130_fd_sc_hd__decap_12 FILLER_11_3 ();
 sky130_fd_sc_hd__fill_1 FILLER_11_31 ();
 sky130_fd_sc_hd__decap_12 FILLER_11_36 ();
 sky130_fd_sc_hd__decap_8 FILLER_11_48 ();
 sky130_fd_sc_hd__decap_12 FILLER_11_57 ();
 sky130_fd_sc_hd__decap_12 FILLER_11_69 ();
 sky130_fd_sc_hd__decap_8 FILLER_11_81 ();
 sky130_fd_sc_hd__decap_3 FILLER_11_89 ();
 sky130_fd_sc_hd__decap_12 FILLER_12_104 ();
 sky130_fd_sc_hd__fill_1 FILLER_12_11 ();
 sky130_fd_sc_hd__decap_12 FILLER_12_116 ();
 sky130_fd_sc_hd__decap_12 FILLER_12_128 ();
 sky130_fd_sc_hd__decap_12 FILLER_12_141 ();
 sky130_fd_sc_hd__decap_4 FILLER_12_153 ();
 sky130_fd_sc_hd__fill_1 FILLER_12_27 ();
 sky130_fd_sc_hd__decap_12 FILLER_12_29 ();
 sky130_fd_sc_hd__fill_1 FILLER_12_41 ();
 sky130_fd_sc_hd__decap_4 FILLER_12_80 ();
 sky130_fd_sc_hd__decap_6 FILLER_12_85 ();
 sky130_fd_sc_hd__fill_2 FILLER_13_102 ();
 sky130_fd_sc_hd__decap_12 FILLER_13_11 ();
 sky130_fd_sc_hd__decap_12 FILLER_13_113 ();
 sky130_fd_sc_hd__decap_12 FILLER_13_125 ();
 sky130_fd_sc_hd__decap_12 FILLER_13_137 ();
 sky130_fd_sc_hd__decap_8 FILLER_13_149 ();
 sky130_fd_sc_hd__decap_8 FILLER_13_23 ();
 sky130_fd_sc_hd__fill_1 FILLER_13_31 ();
 sky130_fd_sc_hd__decap_8 FILLER_13_57 ();
 sky130_fd_sc_hd__fill_2 FILLER_13_65 ();
 sky130_fd_sc_hd__fill_2 FILLER_13_92 ();
 sky130_fd_sc_hd__decap_12 FILLER_14_101 ();
 sky130_fd_sc_hd__fill_1 FILLER_14_11 ();
 sky130_fd_sc_hd__decap_12 FILLER_14_113 ();
 sky130_fd_sc_hd__decap_12 FILLER_14_125 ();
 sky130_fd_sc_hd__decap_3 FILLER_14_137 ();
 sky130_fd_sc_hd__decap_12 FILLER_14_141 ();
 sky130_fd_sc_hd__decap_4 FILLER_14_153 ();
 sky130_fd_sc_hd__decap_6 FILLER_14_21 ();
 sky130_fd_sc_hd__fill_1 FILLER_14_27 ();
 sky130_fd_sc_hd__decap_8 FILLER_14_29 ();
 sky130_fd_sc_hd__decap_8 FILLER_14_3 ();
 sky130_fd_sc_hd__decap_3 FILLER_14_48 ();
 sky130_fd_sc_hd__decap_12 FILLER_14_59 ();
 sky130_fd_sc_hd__decap_3 FILLER_14_71 ();
 sky130_fd_sc_hd__decap_3 FILLER_14_81 ();
 sky130_fd_sc_hd__decap_4 FILLER_15_107 ();
 sky130_fd_sc_hd__fill_1 FILLER_15_111 ();
 sky130_fd_sc_hd__decap_12 FILLER_15_113 ();
 sky130_fd_sc_hd__decap_12 FILLER_15_125 ();
 sky130_fd_sc_hd__decap_12 FILLER_15_137 ();
 sky130_fd_sc_hd__decap_8 FILLER_15_149 ();
 sky130_fd_sc_hd__decap_12 FILLER_15_30 ();
 sky130_fd_sc_hd__decap_6 FILLER_15_42 ();
 sky130_fd_sc_hd__decap_12 FILLER_15_57 ();
 sky130_fd_sc_hd__decap_12 FILLER_15_69 ();
 sky130_fd_sc_hd__decap_3 FILLER_15_7 ();
 sky130_fd_sc_hd__decap_3 FILLER_15_81 ();
 sky130_fd_sc_hd__decap_12 FILLER_15_95 ();
 sky130_fd_sc_hd__decap_12 FILLER_16_109 ();
 sky130_fd_sc_hd__decap_12 FILLER_16_121 ();
 sky130_fd_sc_hd__decap_6 FILLER_16_133 ();
 sky130_fd_sc_hd__fill_1 FILLER_16_139 ();
 sky130_fd_sc_hd__decap_12 FILLER_16_141 ();
 sky130_fd_sc_hd__decap_4 FILLER_16_153 ();
 sky130_fd_sc_hd__decap_8 FILLER_16_19 ();
 sky130_fd_sc_hd__fill_1 FILLER_16_27 ();
 sky130_fd_sc_hd__decap_12 FILLER_16_29 ();
 sky130_fd_sc_hd__decap_6 FILLER_16_3 ();
 sky130_fd_sc_hd__decap_3 FILLER_16_41 ();
 sky130_fd_sc_hd__fill_1 FILLER_16_64 ();
 sky130_fd_sc_hd__decap_12 FILLER_16_68 ();
 sky130_fd_sc_hd__decap_4 FILLER_16_80 ();
 sky130_fd_sc_hd__decap_12 FILLER_16_85 ();
 sky130_fd_sc_hd__fill_1 FILLER_16_9 ();
 sky130_fd_sc_hd__decap_12 FILLER_16_97 ();
 sky130_fd_sc_hd__decap_4 FILLER_17_108 ();
 sky130_fd_sc_hd__decap_12 FILLER_17_113 ();
 sky130_fd_sc_hd__decap_12 FILLER_17_125 ();
 sky130_fd_sc_hd__decap_12 FILLER_17_137 ();
 sky130_fd_sc_hd__decap_8 FILLER_17_149 ();
 sky130_fd_sc_hd__decap_12 FILLER_17_15 ();
 sky130_fd_sc_hd__decap_12 FILLER_17_27 ();
 sky130_fd_sc_hd__decap_12 FILLER_17_3 ();
 sky130_fd_sc_hd__decap_4 FILLER_17_39 ();
 sky130_fd_sc_hd__decap_6 FILLER_17_57 ();
 sky130_fd_sc_hd__fill_1 FILLER_17_63 ();
 sky130_fd_sc_hd__decap_12 FILLER_17_84 ();
 sky130_fd_sc_hd__decap_12 FILLER_17_96 ();
 sky130_fd_sc_hd__decap_12 FILLER_18_123 ();
 sky130_fd_sc_hd__decap_4 FILLER_18_135 ();
 sky130_fd_sc_hd__fill_1 FILLER_18_139 ();
 sky130_fd_sc_hd__decap_12 FILLER_18_141 ();
 sky130_fd_sc_hd__decap_12 FILLER_18_15 ();
 sky130_fd_sc_hd__decap_4 FILLER_18_153 ();
 sky130_fd_sc_hd__fill_1 FILLER_18_27 ();
 sky130_fd_sc_hd__decap_12 FILLER_18_29 ();
 sky130_fd_sc_hd__decap_12 FILLER_18_3 ();
 sky130_fd_sc_hd__decap_12 FILLER_18_41 ();
 sky130_fd_sc_hd__decap_12 FILLER_18_53 ();
 sky130_fd_sc_hd__decap_8 FILLER_18_65 ();
 sky130_fd_sc_hd__fill_2 FILLER_18_73 ();
 sky130_fd_sc_hd__decap_12 FILLER_18_85 ();
 sky130_fd_sc_hd__decap_6 FILLER_18_97 ();
 sky130_fd_sc_hd__decap_8 FILLER_19_101 ();
 sky130_fd_sc_hd__decap_3 FILLER_19_109 ();
 sky130_fd_sc_hd__decap_12 FILLER_19_113 ();
 sky130_fd_sc_hd__decap_12 FILLER_19_125 ();
 sky130_fd_sc_hd__decap_12 FILLER_19_137 ();
 sky130_fd_sc_hd__decap_4 FILLER_19_149 ();
 sky130_fd_sc_hd__decap_8 FILLER_19_15 ();
 sky130_fd_sc_hd__fill_2 FILLER_19_23 ();
 sky130_fd_sc_hd__decap_12 FILLER_19_3 ();
 sky130_fd_sc_hd__decap_12 FILLER_19_43 ();
 sky130_fd_sc_hd__fill_1 FILLER_19_55 ();
 sky130_fd_sc_hd__decap_12 FILLER_19_57 ();
 sky130_fd_sc_hd__decap_8 FILLER_19_69 ();
 sky130_fd_sc_hd__decap_12 FILLER_1_100 ();
 sky130_fd_sc_hd__decap_3 FILLER_1_11 ();
 sky130_fd_sc_hd__decap_12 FILLER_1_113 ();
 sky130_fd_sc_hd__decap_12 FILLER_1_125 ();
 sky130_fd_sc_hd__decap_12 FILLER_1_137 ();
 sky130_fd_sc_hd__decap_8 FILLER_1_149 ();
 sky130_fd_sc_hd__decap_8 FILLER_1_3 ();
 sky130_fd_sc_hd__decap_8 FILLER_1_47 ();
 sky130_fd_sc_hd__fill_1 FILLER_1_55 ();
 sky130_fd_sc_hd__decap_12 FILLER_1_57 ();
 sky130_fd_sc_hd__fill_1 FILLER_1_69 ();
 sky130_fd_sc_hd__decap_12 FILLER_1_76 ();
 sky130_fd_sc_hd__decap_12 FILLER_1_88 ();
 sky130_fd_sc_hd__decap_12 FILLER_20_119 ();
 sky130_fd_sc_hd__decap_8 FILLER_20_131 ();
 sky130_fd_sc_hd__fill_1 FILLER_20_139 ();
 sky130_fd_sc_hd__decap_12 FILLER_20_141 ();
 sky130_fd_sc_hd__decap_12 FILLER_20_15 ();
 sky130_fd_sc_hd__decap_4 FILLER_20_153 ();
 sky130_fd_sc_hd__fill_1 FILLER_20_27 ();
 sky130_fd_sc_hd__decap_12 FILLER_20_3 ();
 sky130_fd_sc_hd__fill_2 FILLER_20_49 ();
 sky130_fd_sc_hd__decap_12 FILLER_20_69 ();
 sky130_fd_sc_hd__decap_3 FILLER_20_81 ();
 sky130_fd_sc_hd__decap_4 FILLER_20_85 ();
 sky130_fd_sc_hd__fill_1 FILLER_20_89 ();
 sky130_fd_sc_hd__decap_4 FILLER_21_107 ();
 sky130_fd_sc_hd__fill_1 FILLER_21_111 ();
 sky130_fd_sc_hd__decap_12 FILLER_21_113 ();
 sky130_fd_sc_hd__decap_12 FILLER_21_125 ();
 sky130_fd_sc_hd__decap_12 FILLER_21_137 ();
 sky130_fd_sc_hd__decap_8 FILLER_21_149 ();
 sky130_fd_sc_hd__decap_12 FILLER_21_15 ();
 sky130_fd_sc_hd__decap_12 FILLER_21_27 ();
 sky130_fd_sc_hd__decap_12 FILLER_21_3 ();
 sky130_fd_sc_hd__decap_12 FILLER_21_39 ();
 sky130_fd_sc_hd__decap_4 FILLER_21_51 ();
 sky130_fd_sc_hd__fill_1 FILLER_21_55 ();
 sky130_fd_sc_hd__decap_12 FILLER_21_77 ();
 sky130_fd_sc_hd__decap_8 FILLER_21_89 ();
 sky130_fd_sc_hd__fill_1 FILLER_21_97 ();
 sky130_fd_sc_hd__decap_3 FILLER_22_109 ();
 sky130_fd_sc_hd__decap_12 FILLER_22_113 ();
 sky130_fd_sc_hd__fill_2 FILLER_22_125 ();
 sky130_fd_sc_hd__decap_8 FILLER_22_131 ();
 sky130_fd_sc_hd__fill_1 FILLER_22_139 ();
 sky130_fd_sc_hd__decap_12 FILLER_22_141 ();
 sky130_fd_sc_hd__decap_12 FILLER_22_15 ();
 sky130_fd_sc_hd__decap_4 FILLER_22_153 ();
 sky130_fd_sc_hd__fill_1 FILLER_22_27 ();
 sky130_fd_sc_hd__decap_12 FILLER_22_29 ();
 sky130_fd_sc_hd__decap_12 FILLER_22_3 ();
 sky130_fd_sc_hd__decap_6 FILLER_22_41 ();
 sky130_fd_sc_hd__decap_4 FILLER_22_51 ();
 sky130_fd_sc_hd__fill_1 FILLER_22_55 ();
 sky130_fd_sc_hd__decap_12 FILLER_22_57 ();
 sky130_fd_sc_hd__decap_8 FILLER_22_73 ();
 sky130_fd_sc_hd__decap_3 FILLER_22_81 ();
 sky130_fd_sc_hd__decap_12 FILLER_22_85 ();
 sky130_fd_sc_hd__decap_12 FILLER_22_97 ();
 sky130_fd_sc_hd__decap_3 FILLER_2_116 ();
 sky130_fd_sc_hd__decap_12 FILLER_2_122 ();
 sky130_fd_sc_hd__decap_6 FILLER_2_134 ();
 sky130_fd_sc_hd__decap_12 FILLER_2_141 ();
 sky130_fd_sc_hd__decap_12 FILLER_2_15 ();
 sky130_fd_sc_hd__decap_4 FILLER_2_153 ();
 sky130_fd_sc_hd__fill_1 FILLER_2_27 ();
 sky130_fd_sc_hd__decap_12 FILLER_2_3 ();
 sky130_fd_sc_hd__decap_8 FILLER_2_40 ();
 sky130_fd_sc_hd__fill_2 FILLER_2_48 ();
 sky130_fd_sc_hd__decap_8 FILLER_2_70 ();
 sky130_fd_sc_hd__fill_2 FILLER_2_82 ();
 sky130_fd_sc_hd__decap_3 FILLER_2_85 ();
 sky130_fd_sc_hd__decap_4 FILLER_2_91 ();
 sky130_fd_sc_hd__fill_1 FILLER_2_95 ();
 sky130_fd_sc_hd__decap_3 FILLER_3_101 ();
 sky130_fd_sc_hd__decap_12 FILLER_3_113 ();
 sky130_fd_sc_hd__decap_12 FILLER_3_125 ();
 sky130_fd_sc_hd__decap_12 FILLER_3_137 ();
 sky130_fd_sc_hd__decap_8 FILLER_3_149 ();
 sky130_fd_sc_hd__decap_12 FILLER_3_15 ();
 sky130_fd_sc_hd__decap_12 FILLER_3_27 ();
 sky130_fd_sc_hd__decap_12 FILLER_3_3 ();
 sky130_fd_sc_hd__decap_4 FILLER_3_39 ();
 sky130_fd_sc_hd__fill_1 FILLER_3_43 ();
 sky130_fd_sc_hd__decap_6 FILLER_3_50 ();
 sky130_fd_sc_hd__decap_8 FILLER_3_77 ();
 sky130_fd_sc_hd__decap_3 FILLER_3_85 ();
 sky130_fd_sc_hd__decap_12 FILLER_4_110 ();
 sky130_fd_sc_hd__decap_12 FILLER_4_122 ();
 sky130_fd_sc_hd__decap_6 FILLER_4_134 ();
 sky130_fd_sc_hd__decap_12 FILLER_4_141 ();
 sky130_fd_sc_hd__decap_12 FILLER_4_15 ();
 sky130_fd_sc_hd__decap_4 FILLER_4_153 ();
 sky130_fd_sc_hd__fill_1 FILLER_4_27 ();
 sky130_fd_sc_hd__decap_12 FILLER_4_29 ();
 sky130_fd_sc_hd__decap_12 FILLER_4_3 ();
 sky130_fd_sc_hd__decap_12 FILLER_4_41 ();
 sky130_fd_sc_hd__decap_8 FILLER_4_53 ();
 sky130_fd_sc_hd__fill_2 FILLER_4_61 ();
 sky130_fd_sc_hd__decap_12 FILLER_4_68 ();
 sky130_fd_sc_hd__decap_4 FILLER_4_80 ();
 sky130_fd_sc_hd__decap_8 FILLER_4_85 ();
 sky130_fd_sc_hd__fill_1 FILLER_4_93 ();
 sky130_fd_sc_hd__decap_6 FILLER_5_105 ();
 sky130_fd_sc_hd__fill_1 FILLER_5_111 ();
 sky130_fd_sc_hd__decap_12 FILLER_5_113 ();
 sky130_fd_sc_hd__decap_12 FILLER_5_125 ();
 sky130_fd_sc_hd__decap_12 FILLER_5_137 ();
 sky130_fd_sc_hd__decap_8 FILLER_5_149 ();
 sky130_fd_sc_hd__decap_12 FILLER_5_15 ();
 sky130_fd_sc_hd__decap_8 FILLER_5_27 ();
 sky130_fd_sc_hd__decap_12 FILLER_5_3 ();
 sky130_fd_sc_hd__decap_3 FILLER_5_35 ();
 sky130_fd_sc_hd__decap_8 FILLER_5_45 ();
 sky130_fd_sc_hd__decap_3 FILLER_5_53 ();
 sky130_fd_sc_hd__decap_12 FILLER_5_65 ();
 sky130_fd_sc_hd__decap_12 FILLER_5_77 ();
 sky130_fd_sc_hd__decap_8 FILLER_5_89 ();
 sky130_fd_sc_hd__decap_3 FILLER_5_97 ();
 sky130_fd_sc_hd__decap_12 FILLER_6_109 ();
 sky130_fd_sc_hd__decap_12 FILLER_6_121 ();
 sky130_fd_sc_hd__decap_6 FILLER_6_133 ();
 sky130_fd_sc_hd__fill_1 FILLER_6_139 ();
 sky130_fd_sc_hd__decap_12 FILLER_6_141 ();
 sky130_fd_sc_hd__decap_4 FILLER_6_153 ();
 sky130_fd_sc_hd__decap_4 FILLER_6_3 ();
 sky130_fd_sc_hd__decap_12 FILLER_6_45 ();
 sky130_fd_sc_hd__decap_12 FILLER_6_57 ();
 sky130_fd_sc_hd__decap_12 FILLER_6_69 ();
 sky130_fd_sc_hd__fill_1 FILLER_6_7 ();
 sky130_fd_sc_hd__decap_3 FILLER_6_81 ();
 sky130_fd_sc_hd__decap_12 FILLER_6_85 ();
 sky130_fd_sc_hd__decap_12 FILLER_6_97 ();
 sky130_fd_sc_hd__fill_1 FILLER_7_111 ();
 sky130_fd_sc_hd__decap_12 FILLER_7_113 ();
 sky130_fd_sc_hd__decap_12 FILLER_7_125 ();
 sky130_fd_sc_hd__decap_12 FILLER_7_137 ();
 sky130_fd_sc_hd__decap_8 FILLER_7_149 ();
 sky130_fd_sc_hd__decap_6 FILLER_7_15 ();
 sky130_fd_sc_hd__decap_12 FILLER_7_3 ();
 sky130_fd_sc_hd__decap_12 FILLER_7_40 ();
 sky130_fd_sc_hd__decap_4 FILLER_7_52 ();
 sky130_fd_sc_hd__decap_4 FILLER_7_57 ();
 sky130_fd_sc_hd__decap_12 FILLER_7_66 ();
 sky130_fd_sc_hd__decap_12 FILLER_7_78 ();
 sky130_fd_sc_hd__decap_4 FILLER_7_90 ();
 sky130_fd_sc_hd__decap_12 FILLER_7_99 ();
 sky130_fd_sc_hd__decap_12 FILLER_8_110 ();
 sky130_fd_sc_hd__decap_12 FILLER_8_122 ();
 sky130_fd_sc_hd__decap_6 FILLER_8_134 ();
 sky130_fd_sc_hd__decap_12 FILLER_8_141 ();
 sky130_fd_sc_hd__decap_4 FILLER_8_153 ();
 sky130_fd_sc_hd__fill_2 FILLER_8_26 ();
 sky130_fd_sc_hd__decap_12 FILLER_8_29 ();
 sky130_fd_sc_hd__decap_8 FILLER_8_41 ();
 sky130_fd_sc_hd__fill_2 FILLER_8_49 ();
 sky130_fd_sc_hd__decap_12 FILLER_8_7 ();
 sky130_fd_sc_hd__decap_8 FILLER_8_75 ();
 sky130_fd_sc_hd__fill_1 FILLER_8_83 ();
 sky130_fd_sc_hd__decap_4 FILLER_8_85 ();
 sky130_fd_sc_hd__fill_1 FILLER_8_89 ();
 sky130_fd_sc_hd__fill_1 FILLER_9_102 ();
 sky130_fd_sc_hd__decap_3 FILLER_9_11 ();
 sky130_fd_sc_hd__fill_1 FILLER_9_111 ();
 sky130_fd_sc_hd__decap_12 FILLER_9_113 ();
 sky130_fd_sc_hd__decap_12 FILLER_9_125 ();
 sky130_fd_sc_hd__decap_12 FILLER_9_137 ();
 sky130_fd_sc_hd__decap_4 FILLER_9_149 ();
 sky130_fd_sc_hd__decap_8 FILLER_9_3 ();
 sky130_fd_sc_hd__decap_12 FILLER_9_34 ();
 sky130_fd_sc_hd__decap_8 FILLER_9_46 ();
 sky130_fd_sc_hd__fill_2 FILLER_9_54 ();
 sky130_fd_sc_hd__decap_4 FILLER_9_57 ();
 sky130_fd_sc_hd__fill_1 FILLER_9_61 ();
 sky130_fd_sc_hd__decap_12 FILLER_9_82 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_0_Left_23 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_0_Right_0 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_10_Left_33 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_10_Right_10 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_11_Left_34 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_11_Right_11 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_12_Left_35 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_12_Right_12 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_13_Left_36 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_13_Right_13 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_14_Left_37 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_14_Right_14 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_15_Left_38 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_15_Right_15 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_16_Left_39 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_16_Right_16 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_17_Left_40 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_17_Right_17 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_18_Left_41 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_18_Right_18 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_19_Left_42 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_19_Right_19 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_1_Left_24 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_1_Right_1 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_20_Left_43 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_20_Right_20 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_21_Left_44 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_21_Right_21 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_22_Left_45 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_22_Right_22 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_2_Left_25 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_2_Right_2 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_3_Left_26 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_3_Right_3 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_4_Left_27 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_4_Right_4 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_5_Left_28 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_5_Right_5 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_6_Left_29 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_6_Right_6 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_7_Left_30 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_7_Right_7 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_8_Left_31 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_8_Right_8 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_9_Left_32 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_9_Right_9 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_46 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_47 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_48 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_49 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_50 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_10_73 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_10_74 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_10_75 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_11_76 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_11_77 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_12_78 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_12_79 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_12_80 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_13_81 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_13_82 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_14_83 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_14_84 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_14_85 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_15_86 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_15_87 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_16_88 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_16_89 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_16_90 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_17_91 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_17_92 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_18_93 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_18_94 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_18_95 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_19_96 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_19_97 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_1_51 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_1_52 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_20_100 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_20_98 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_20_99 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_21_101 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_21_102 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_22_103 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_22_104 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_22_105 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_22_106 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_22_107 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_2_53 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_2_54 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_2_55 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_3_56 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_3_57 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_4_58 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_4_59 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_4_60 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_5_61 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_5_62 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_6_63 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_6_64 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_6_65 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_7_66 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_7_67 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_8_68 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_8_69 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_8_70 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_9_71 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_9_72 ();
 sky130_fd_sc_hd__buf_6 _051_ (.A(net18),
    .X(_017_));
 sky130_fd_sc_hd__a21boi_2 _052_ (.A1(\u_p2s.bit_cnt_q[0] ),
    .A2(\u_p2s.bit_cnt_q[1] ),
    .B1_N(_017_),
    .Y(_018_));
 sky130_fd_sc_hd__mux2_2 _053_ (.A0(\u_s2p.next_word[2] ),
    .A1(\u_s2p.next_word[1] ),
    .S(_020_),
    .X(_024_));
 sky130_fd_sc_hd__buf_2 _054_ (.A(_024_),
    .X(_015_));
 sky130_fd_sc_hd__xnor2_1 _055_ (.A(net21),
    .B(_020_),
    .Y(_014_));
 sky130_fd_sc_hd__nand2b_1 _056_ (.A_N(_017_),
    .B(net17),
    .Y(_025_));
 sky130_fd_sc_hd__buf_2 _057_ (.A(net5),
    .X(_026_));
 sky130_fd_sc_hd__mux2i_1 _058_ (.A0(_026_),
    .A1(net27),
    .S(_019_),
    .Y(_027_));
 sky130_fd_sc_hd__nor3b_1 _059_ (.A(net6),
    .B(_019_),
    .C_N(_026_),
    .Y(_028_));
 sky130_fd_sc_hd__a21oi_2 _060_ (.A1(_025_),
    .A2(_027_),
    .B1(_028_),
    .Y(_013_));
 sky130_fd_sc_hd__mux2_2 _061_ (.A0(\u_s2p.next_word[1] ),
    .A1(\u_s2p.next_word[0] ),
    .S(_020_),
    .X(_029_));
 sky130_fd_sc_hd__buf_2 _062_ (.A(_029_),
    .X(_012_));
 sky130_fd_sc_hd__buf_6 _063_ (.A(_018_),
    .X(_019_));
 sky130_fd_sc_hd__nand3b_1 _064_ (.A_N(net1),
    .B(net3),
    .C(net4),
    .Y(_030_));
 sky130_fd_sc_hd__nand3_1 _065_ (.A(_017_),
    .B(net17),
    .C(net1),
    .Y(_031_));
 sky130_fd_sc_hd__nand2_1 _066_ (.A(net24),
    .B(_020_),
    .Y(_032_));
 sky130_fd_sc_hd__nand3_1 _067_ (.A(_030_),
    .B(_031_),
    .C(_032_),
    .Y(_011_));
 sky130_fd_sc_hd__nand2b_1 _068_ (.A_N(_020_),
    .B(\u_s2p.bit_cnt_q[0] ),
    .Y(_033_));
 sky130_fd_sc_hd__xnor2_2 _069_ (.A(net22),
    .B(_033_),
    .Y(_010_));
 sky130_fd_sc_hd__nand2b_1 _070_ (.A_N(_017_),
    .B(net27),
    .Y(_034_));
 sky130_fd_sc_hd__mux2i_1 _071_ (.A0(_026_),
    .A1(\u_p2s.shift_reg_q[2] ),
    .S(_019_),
    .Y(_035_));
 sky130_fd_sc_hd__nor3b_1 _072_ (.A(net7),
    .B(_019_),
    .C_N(_026_),
    .Y(_036_));
 sky130_fd_sc_hd__a21oi_2 _073_ (.A1(_034_),
    .A2(_035_),
    .B1(_036_),
    .Y(_009_));
 sky130_fd_sc_hd__inv_2 _074_ (.A(_019_),
    .Y(net16));
 sky130_fd_sc_hd__nand2b_1 _075_ (.A_N(_026_),
    .B(\u_p2s.bit_cnt_q[0] ),
    .Y(_037_));
 sky130_fd_sc_hd__mux2i_1 _076_ (.A0(_037_),
    .A1(net26),
    .S(_017_),
    .Y(_008_));
 sky130_fd_sc_hd__inv_1 _077_ (.A(\u_p2s.shift_reg_q[3] ),
    .Y(_038_));
 sky130_fd_sc_hd__nand2_1 _078_ (.A(net9),
    .B(_026_),
    .Y(_039_));
 sky130_fd_sc_hd__o32ai_2 _079_ (.A1(_017_),
    .A2(_038_),
    .A3(_026_),
    .B1(_019_),
    .B2(_039_),
    .Y(_007_));
 sky130_fd_sc_hd__mux2_2 _080_ (.A0(net13),
    .A1(\u_s2p.next_word[2] ),
    .S(_000_),
    .X(_040_));
 sky130_fd_sc_hd__buf_6 _081_ (.A(_040_),
    .X(_006_));
 sky130_fd_sc_hd__nor3b_1 _082_ (.A(net8),
    .B(_019_),
    .C_N(net5),
    .Y(_041_));
 sky130_fd_sc_hd__nor2b_1 _083_ (.A(_017_),
    .B_N(\u_p2s.shift_reg_q[2] ),
    .Y(_042_));
 sky130_fd_sc_hd__nor3_1 _084_ (.A(_026_),
    .B(_019_),
    .C(_042_),
    .Y(_043_));
 sky130_fd_sc_hd__mux2i_4 _085_ (.A0(net4),
    .A1(net18),
    .S(net1),
    .Y(_020_));
 sky130_fd_sc_hd__a211oi_4 _086_ (.A1(_038_),
    .A2(_019_),
    .B1(_041_),
    .C1(_043_),
    .Y(_005_));
 sky130_fd_sc_hd__mux2_2 _087_ (.A0(net11),
    .A1(\u_s2p.next_word[0] ),
    .S(_000_),
    .X(_044_));
 sky130_fd_sc_hd__buf_6 _088_ (.A(_044_),
    .X(_004_));
 sky130_fd_sc_hd__mux2_2 _089_ (.A0(net12),
    .A1(\u_s2p.next_word[1] ),
    .S(_000_),
    .X(_045_));
 sky130_fd_sc_hd__buf_6 _090_ (.A(_045_),
    .X(_003_));
 sky130_fd_sc_hd__nand2b_1 _091_ (.A_N(_017_),
    .B(\u_p2s.bit_cnt_q[1] ),
    .Y(_046_));
 sky130_fd_sc_hd__xor2_1 _092_ (.A(\u_p2s.bit_cnt_q[0] ),
    .B(\u_p2s.bit_cnt_q[1] ),
    .X(_047_));
 sky130_fd_sc_hd__nand2_1 _093_ (.A(_017_),
    .B(_047_),
    .Y(_048_));
 sky130_fd_sc_hd__o21ai_1 _094_ (.A1(_026_),
    .A2(_046_),
    .B1(_048_),
    .Y(_002_));
 sky130_fd_sc_hd__and3_1 _095_ (.A(_017_),
    .B(\u_p2s.bit_cnt_q[0] ),
    .C(\u_p2s.bit_cnt_q[1] ),
    .X(_049_));
 sky130_fd_sc_hd__nand2_1 _096_ (.A(\u_s2p.bit_cnt_q[1] ),
    .B(\u_s2p.bit_cnt_q[0] ),
    .Y(_021_));
 sky130_fd_sc_hd__buf_1 _097_ (.A(_049_),
    .X(net15));
 sky130_fd_sc_hd__or2_2 _098_ (.A(_026_),
    .B(_019_),
    .X(_050_));
 sky130_fd_sc_hd__buf_2 _099_ (.A(_050_),
    .X(_001_));
 sky130_fd_sc_hd__nor2_8 _100_ (.A(_020_),
    .B(_021_),
    .Y(_000_));
 sky130_fd_sc_hd__mux2_2 _101_ (.A0(net3),
    .A1(net17),
    .S(net1),
    .X(_022_));
 sky130_fd_sc_hd__mux2_2 _102_ (.A0(net14),
    .A1(_022_),
    .S(_000_),
    .X(_023_));
 sky130_fd_sc_hd__buf_6 _103_ (.A(_023_),
    .X(_016_));
 sky130_fd_sc_hd__dfrtp_1 _104_ (.CLK(clknet_1_0__leaf_clk),
    .D(_001_),
    .RESET_B(net19),
    .Q(net18));
 sky130_fd_sc_hd__dfrtp_1 _105_ (.CLK(clknet_1_1__leaf_clk),
    .D(_000_),
    .RESET_B(net19),
    .Q(net10));
 sky130_fd_sc_hd__dfrtp_1 _106_ (.CLK(clknet_1_1__leaf_clk),
    .D(_004_),
    .RESET_B(net19),
    .Q(net11));
 sky130_fd_sc_hd__dfrtp_1 _107_ (.CLK(clknet_1_1__leaf_clk),
    .D(_003_),
    .RESET_B(net19),
    .Q(net12));
 sky130_fd_sc_hd__dfrtp_1 _108_ (.CLK(clknet_1_1__leaf_clk),
    .D(_006_),
    .RESET_B(net20),
    .Q(net13));
 sky130_fd_sc_hd__dfrtp_1 _109_ (.CLK(clknet_1_1__leaf_clk),
    .D(_016_),
    .RESET_B(net20),
    .Q(net14));
 sky130_fd_sc_hd__dfrtp_1 _110_ (.CLK(clknet_1_1__leaf_clk),
    .D(_012_),
    .RESET_B(net20),
    .Q(\u_s2p.next_word[0] ));
 sky130_fd_sc_hd__dfrtp_1 _111_ (.CLK(clknet_1_1__leaf_clk),
    .D(_015_),
    .RESET_B(net20),
    .Q(\u_s2p.next_word[1] ));
 sky130_fd_sc_hd__dfrtp_1 _112_ (.CLK(clknet_1_0__leaf_clk),
    .D(net25),
    .RESET_B(net20),
    .Q(\u_s2p.next_word[2] ));
 sky130_fd_sc_hd__dfrtp_1 _113_ (.CLK(clknet_1_0__leaf_clk),
    .D(_014_),
    .RESET_B(net20),
    .Q(\u_s2p.bit_cnt_q[0] ));
 sky130_fd_sc_hd__dfrtp_1 _114_ (.CLK(clknet_1_1__leaf_clk),
    .D(net23),
    .RESET_B(net20),
    .Q(\u_s2p.bit_cnt_q[1] ));
 sky130_fd_sc_hd__dfrtp_1 _115_ (.CLK(clknet_1_0__leaf_clk),
    .D(_013_),
    .RESET_B(net19),
    .Q(net17));
 sky130_fd_sc_hd__dfrtp_1 _116_ (.CLK(clknet_1_0__leaf_clk),
    .D(net28),
    .RESET_B(net19),
    .Q(\u_p2s.shift_reg_q[1] ));
 sky130_fd_sc_hd__dfrtp_1 _117_ (.CLK(clknet_1_0__leaf_clk),
    .D(_005_),
    .RESET_B(net19),
    .Q(\u_p2s.shift_reg_q[2] ));
 sky130_fd_sc_hd__dfrtp_1 _118_ (.CLK(clknet_1_0__leaf_clk),
    .D(_007_),
    .RESET_B(net19),
    .Q(\u_p2s.shift_reg_q[3] ));
 sky130_fd_sc_hd__dfrtp_1 _119_ (.CLK(clknet_1_0__leaf_clk),
    .D(_008_),
    .RESET_B(net19),
    .Q(\u_p2s.bit_cnt_q[0] ));
 sky130_fd_sc_hd__dfrtp_1 _120_ (.CLK(clknet_1_0__leaf_clk),
    .D(_002_),
    .RESET_B(net19),
    .Q(\u_p2s.bit_cnt_q[1] ));
 sky130_fd_sc_hd__clkbuf_16 clkbuf_0_clk (.A(clk),
    .X(clknet_0_clk));
 sky130_fd_sc_hd__clkbuf_16 clkbuf_1_0__f_clk (.A(clknet_0_clk),
    .X(clknet_1_0__leaf_clk));
 sky130_fd_sc_hd__clkbuf_16 clkbuf_1_1__f_clk (.A(clknet_0_clk),
    .X(clknet_1_1__leaf_clk));
 sky130_fd_sc_hd__clkbuf_1 clkload0 (.A(clknet_1_1__leaf_clk));
 sky130_fd_sc_hd__clkdlybuf4s50_1 fanout19 (.A(net2),
    .X(net19));
 sky130_fd_sc_hd__clkdlybuf4s50_1 fanout20 (.A(net2),
    .X(net20));
 sky130_fd_sc_hd__dlygate4sd3_1 hold21 (.A(\u_s2p.bit_cnt_q[0] ),
    .X(net21));
 sky130_fd_sc_hd__dlygate4sd3_1 hold22 (.A(\u_s2p.bit_cnt_q[1] ),
    .X(net22));
 sky130_fd_sc_hd__dlygate4sd3_1 hold23 (.A(_010_),
    .X(net23));
 sky130_fd_sc_hd__dlygate4sd3_1 hold24 (.A(\u_s2p.next_word[2] ),
    .X(net24));
 sky130_fd_sc_hd__dlygate4sd3_1 hold25 (.A(_011_),
    .X(net25));
 sky130_fd_sc_hd__dlygate4sd3_1 hold26 (.A(\u_p2s.bit_cnt_q[0] ),
    .X(net26));
 sky130_fd_sc_hd__dlygate4sd3_1 hold27 (.A(\u_p2s.shift_reg_q[1] ),
    .X(net27));
 sky130_fd_sc_hd__dlygate4sd3_1 hold28 (.A(_009_),
    .X(net28));
 sky130_fd_sc_hd__buf_2 input1 (.A(loopback_en_i),
    .X(net1));
 sky130_fd_sc_hd__buf_2 input2 (.A(rst_n),
    .X(net2));
 sky130_fd_sc_hd__buf_2 input3 (.A(rx_serial_i),
    .X(net3));
 sky130_fd_sc_hd__buf_2 input4 (.A(rx_serial_valid_i),
    .X(net4));
 sky130_fd_sc_hd__buf_2 input5 (.A(tx_load_i),
    .X(net5));
 sky130_fd_sc_hd__buf_2 input6 (.A(tx_p_data_i[0]),
    .X(net6));
 sky130_fd_sc_hd__buf_2 input7 (.A(tx_p_data_i[1]),
    .X(net7));
 sky130_fd_sc_hd__buf_2 input8 (.A(tx_p_data_i[2]),
    .X(net8));
 sky130_fd_sc_hd__buf_2 input9 (.A(tx_p_data_i[3]),
    .X(net9));
 sky130_fd_sc_hd__buf_2 output10 (.A(net10),
    .X(rx_data_ready_o));
 sky130_fd_sc_hd__buf_2 output11 (.A(net11),
    .X(rx_p_data_o[0]));
 sky130_fd_sc_hd__buf_2 output12 (.A(net12),
    .X(rx_p_data_o[1]));
 sky130_fd_sc_hd__buf_2 output13 (.A(net13),
    .X(rx_p_data_o[2]));
 sky130_fd_sc_hd__buf_2 output14 (.A(net14),
    .X(rx_p_data_o[3]));
 sky130_fd_sc_hd__buf_2 output15 (.A(net15),
    .X(tx_done_o));
 sky130_fd_sc_hd__buf_2 output16 (.A(net16),
    .X(tx_ready_o));
 sky130_fd_sc_hd__buf_2 output17 (.A(net17),
    .X(tx_serial_o));
 sky130_fd_sc_hd__buf_2 output18 (.A(net18),
    .X(tx_serial_valid_o));
endmodule
