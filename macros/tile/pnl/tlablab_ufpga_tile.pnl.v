module tlablab_ufpga_tile (cfg_clr_n,
    clk,
    hold,
    rst_n,
    VPWR,
    VGND,
    cfg_d,
    cfg_we,
    out,
    q,
    qx,
    u);
 input cfg_clr_n;
 input clk;
 input hold;
 input rst_n;
 inout VPWR;
 inout VGND;
 input [24:0] cfg_d;
 input [3:0] cfg_we;
 output [3:0] out;
 output [3:0] q;
 input [3:0] qx;
 input [7:0] u;

 wire _000_;
 wire _001_;
 wire _002_;
 wire _003_;
 wire \g_clb[0].u_clb.cfg[0] ;
 wire \g_clb[0].u_clb.cfg[10] ;
 wire \g_clb[0].u_clb.cfg[11] ;
 wire \g_clb[0].u_clb.cfg[12] ;
 wire \g_clb[0].u_clb.cfg[13] ;
 wire \g_clb[0].u_clb.cfg[14] ;
 wire \g_clb[0].u_clb.cfg[15] ;
 wire \g_clb[0].u_clb.cfg[16] ;
 wire \g_clb[0].u_clb.cfg[17] ;
 wire \g_clb[0].u_clb.cfg[18] ;
 wire \g_clb[0].u_clb.cfg[19] ;
 wire \g_clb[0].u_clb.cfg[1] ;
 wire \g_clb[0].u_clb.cfg[20] ;
 wire \g_clb[0].u_clb.cfg[21] ;
 wire \g_clb[0].u_clb.cfg[22] ;
 wire \g_clb[0].u_clb.cfg[23] ;
 wire \g_clb[0].u_clb.cfg[24] ;
 wire \g_clb[0].u_clb.cfg[2] ;
 wire \g_clb[0].u_clb.cfg[3] ;
 wire \g_clb[0].u_clb.cfg[4] ;
 wire \g_clb[0].u_clb.cfg[5] ;
 wire \g_clb[0].u_clb.cfg[6] ;
 wire \g_clb[0].u_clb.cfg[7] ;
 wire \g_clb[0].u_clb.cfg[8] ;
 wire \g_clb[0].u_clb.cfg[9] ;
 wire \g_clb[0].u_clb.g_in[0].u_mux.x ;
 wire \g_clb[0].u_clb.g_in[1].u_mux.x ;
 wire \g_clb[0].u_clb.g_in[2].u_mux.x ;
 wire \g_clb[0].u_clb.g_in[3].u_mux.x ;
 wire \g_clb[0].u_clb.g_lut[0].u_mux.x ;
 wire \g_clb[0].u_clb.g_lut[1].u_mux.x ;
 wire \g_clb[0].u_clb.g_lut[2].u_mux.x ;
 wire \g_clb[0].u_clb.g_lut[3].u_mux.x ;
 wire \g_clb[0].u_clb.lut_out ;
 wire \g_clb[0].u_clb.out ;
 wire \g_clb[0].u_clb.q ;
 wire \g_clb[1].u_clb.cfg[0] ;
 wire \g_clb[1].u_clb.cfg[10] ;
 wire \g_clb[1].u_clb.cfg[11] ;
 wire \g_clb[1].u_clb.cfg[12] ;
 wire \g_clb[1].u_clb.cfg[13] ;
 wire \g_clb[1].u_clb.cfg[14] ;
 wire \g_clb[1].u_clb.cfg[15] ;
 wire \g_clb[1].u_clb.cfg[16] ;
 wire \g_clb[1].u_clb.cfg[17] ;
 wire \g_clb[1].u_clb.cfg[18] ;
 wire \g_clb[1].u_clb.cfg[19] ;
 wire \g_clb[1].u_clb.cfg[1] ;
 wire \g_clb[1].u_clb.cfg[20] ;
 wire \g_clb[1].u_clb.cfg[21] ;
 wire \g_clb[1].u_clb.cfg[22] ;
 wire \g_clb[1].u_clb.cfg[23] ;
 wire \g_clb[1].u_clb.cfg[24] ;
 wire \g_clb[1].u_clb.cfg[2] ;
 wire \g_clb[1].u_clb.cfg[3] ;
 wire \g_clb[1].u_clb.cfg[4] ;
 wire \g_clb[1].u_clb.cfg[5] ;
 wire \g_clb[1].u_clb.cfg[6] ;
 wire \g_clb[1].u_clb.cfg[7] ;
 wire \g_clb[1].u_clb.cfg[8] ;
 wire \g_clb[1].u_clb.cfg[9] ;
 wire \g_clb[1].u_clb.g_in[0].u_mux.x ;
 wire \g_clb[1].u_clb.g_in[1].u_mux.x ;
 wire \g_clb[1].u_clb.g_in[2].u_mux.x ;
 wire \g_clb[1].u_clb.g_in[3].u_mux.x ;
 wire \g_clb[1].u_clb.g_lut[0].u_mux.x ;
 wire \g_clb[1].u_clb.g_lut[1].u_mux.x ;
 wire \g_clb[1].u_clb.g_lut[2].u_mux.x ;
 wire \g_clb[1].u_clb.g_lut[3].u_mux.x ;
 wire \g_clb[1].u_clb.lut_out ;
 wire \g_clb[1].u_clb.out ;
 wire \g_clb[1].u_clb.q ;
 wire \g_clb[2].u_clb.cfg[0] ;
 wire \g_clb[2].u_clb.cfg[10] ;
 wire \g_clb[2].u_clb.cfg[11] ;
 wire \g_clb[2].u_clb.cfg[12] ;
 wire \g_clb[2].u_clb.cfg[13] ;
 wire \g_clb[2].u_clb.cfg[14] ;
 wire \g_clb[2].u_clb.cfg[15] ;
 wire \g_clb[2].u_clb.cfg[16] ;
 wire \g_clb[2].u_clb.cfg[17] ;
 wire \g_clb[2].u_clb.cfg[18] ;
 wire \g_clb[2].u_clb.cfg[19] ;
 wire \g_clb[2].u_clb.cfg[1] ;
 wire \g_clb[2].u_clb.cfg[20] ;
 wire \g_clb[2].u_clb.cfg[21] ;
 wire \g_clb[2].u_clb.cfg[22] ;
 wire \g_clb[2].u_clb.cfg[23] ;
 wire \g_clb[2].u_clb.cfg[24] ;
 wire \g_clb[2].u_clb.cfg[2] ;
 wire \g_clb[2].u_clb.cfg[3] ;
 wire \g_clb[2].u_clb.cfg[4] ;
 wire \g_clb[2].u_clb.cfg[5] ;
 wire \g_clb[2].u_clb.cfg[6] ;
 wire \g_clb[2].u_clb.cfg[7] ;
 wire \g_clb[2].u_clb.cfg[8] ;
 wire \g_clb[2].u_clb.cfg[9] ;
 wire \g_clb[2].u_clb.g_in[0].u_mux.x ;
 wire \g_clb[2].u_clb.g_in[1].u_mux.x ;
 wire \g_clb[2].u_clb.g_in[2].u_mux.x ;
 wire \g_clb[2].u_clb.g_in[3].u_mux.x ;
 wire \g_clb[2].u_clb.g_lut[0].u_mux.x ;
 wire \g_clb[2].u_clb.g_lut[1].u_mux.x ;
 wire \g_clb[2].u_clb.g_lut[2].u_mux.x ;
 wire \g_clb[2].u_clb.g_lut[3].u_mux.x ;
 wire \g_clb[2].u_clb.lut_out ;
 wire \g_clb[2].u_clb.out ;
 wire \g_clb[2].u_clb.q ;
 wire \g_clb[3].u_clb.cfg[0] ;
 wire \g_clb[3].u_clb.cfg[10] ;
 wire \g_clb[3].u_clb.cfg[11] ;
 wire \g_clb[3].u_clb.cfg[12] ;
 wire \g_clb[3].u_clb.cfg[13] ;
 wire \g_clb[3].u_clb.cfg[14] ;
 wire \g_clb[3].u_clb.cfg[15] ;
 wire \g_clb[3].u_clb.cfg[16] ;
 wire \g_clb[3].u_clb.cfg[17] ;
 wire \g_clb[3].u_clb.cfg[18] ;
 wire \g_clb[3].u_clb.cfg[19] ;
 wire \g_clb[3].u_clb.cfg[1] ;
 wire \g_clb[3].u_clb.cfg[20] ;
 wire \g_clb[3].u_clb.cfg[21] ;
 wire \g_clb[3].u_clb.cfg[22] ;
 wire \g_clb[3].u_clb.cfg[23] ;
 wire \g_clb[3].u_clb.cfg[24] ;
 wire \g_clb[3].u_clb.cfg[2] ;
 wire \g_clb[3].u_clb.cfg[3] ;
 wire \g_clb[3].u_clb.cfg[4] ;
 wire \g_clb[3].u_clb.cfg[5] ;
 wire \g_clb[3].u_clb.cfg[6] ;
 wire \g_clb[3].u_clb.cfg[7] ;
 wire \g_clb[3].u_clb.cfg[8] ;
 wire \g_clb[3].u_clb.cfg[9] ;
 wire \g_clb[3].u_clb.g_in[0].u_mux.x ;
 wire \g_clb[3].u_clb.g_in[1].u_mux.x ;
 wire \g_clb[3].u_clb.g_in[2].u_mux.x ;
 wire \g_clb[3].u_clb.g_in[3].u_mux.x ;
 wire \g_clb[3].u_clb.g_lut[0].u_mux.x ;
 wire \g_clb[3].u_clb.g_lut[1].u_mux.x ;
 wire \g_clb[3].u_clb.g_lut[2].u_mux.x ;
 wire \g_clb[3].u_clb.g_lut[3].u_mux.x ;
 wire \g_clb[3].u_clb.lut_out ;
 wire \g_clb[3].u_clb.out ;
 wire \g_clb[3].u_clb.q ;
 wire net1;
 wire net2;
 wire net3;
 wire net4;
 wire net5;
 wire net6;
 wire net7;
 wire net8;
 wire net9;
 wire net10;
 wire net11;
 wire net12;
 wire net13;
 wire net14;
 wire net15;
 wire net16;
 wire net17;
 wire net18;
 wire net19;
 wire net20;
 wire net21;
 wire net22;
 wire net23;
 wire net24;
 wire net25;
 wire net26;
 wire net27;
 wire net28;
 wire net29;
 wire net30;
 wire net31;
 wire net32;
 wire net33;
 wire net34;
 wire net35;
 wire net36;
 wire net37;
 wire net38;
 wire net39;
 wire net40;
 wire net41;
 wire net42;
 wire net43;
 wire net44;
 wire net45;
 wire net46;

 sg13cmos5l_decap_8 FILLER_0_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_0_102 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_0_109 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_0_113 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_0_14 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_0_21 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_0_28 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_0_35 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_0_42 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_0_49 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_0_56 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_0_63 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_0_7 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_0_88 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_0_95 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_10_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_10_19 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_10_23 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_10_29 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_10_31 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_10_76 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_11_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_11_110 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_11_21 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_11_4 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_11_67 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_12_106 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_12_113 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_12_72 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_12_74 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_12_90 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_13_60 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_13_97 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_14_112 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_14_15 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_14_37 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_14_57 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_14_62 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_14_69 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_14_79 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_14_86 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_14_90 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_15_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_15_110 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_15_24 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_15_26 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_15_48 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_15_50 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_15_7 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_16_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_16_109 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_16_113 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_16_2 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_16_45 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_16_77 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_17_112 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_17_30 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_17_32 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_17_58 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_17_74 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_18_103 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_18_110 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_18_51 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_19_112 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_19_36 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_19_43 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_19_47 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_19_79 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_19_86 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_19_90 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_1_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_1_101 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_1_108 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_1_112 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_1_19 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_1_36 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_1_43 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_1_50 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_1_57 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_1_64 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_1_80 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_1_87 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_1_94 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_20_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_20_109 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_20_113 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_20_45 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_20_47 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_20_7 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_20_93 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_21_109 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_21_113 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_21_15 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_21_22 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_21_24 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_21_29 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_21_60 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_21_65 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_22_112 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_22_15 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_22_38 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_22_40 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_22_60 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_23_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_23_110 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_23_17 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_23_24 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_23_50 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_23_85 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_24_109 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_24_113 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_24_49 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_25_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_25_112 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_25_7 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_25_80 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_26_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_26_108 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_26_112 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_26_31 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_26_39 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_26_41 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_26_7 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_26_9 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_27_112 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_27_42 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_27_86 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_27_88 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_28_63 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_28_67 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_2_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_2_107 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_2_38 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_2_45 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_2_47 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_2_67 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_2_71 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_3_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_3_113 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_3_25 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_3_32 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_3_36 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_3_57 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_3_59 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_3_7 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_3_79 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_3_9 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_4_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_4_109 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_4_113 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_4_23 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_4_27 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_4_7 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_4_80 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_4_87 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_5_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_5_18 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_5_2 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_5_34 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_5_38 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_5_54 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_5_56 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_6_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_6_105 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_6_112 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_6_41 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_6_43 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_6_74 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_7_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_7_104 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_7_111 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_7_113 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_7_20 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_7_27 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_7_4 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_7_67 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_8_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_8_11 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_8_110 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_8_33 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_8_56 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_8_58 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_8_63 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_8_7 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_8_88 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_9_60 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_9_64 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_1 _004_ (.A0(\g_clb[3].u_clb.lut_out ),
    .A1(\g_clb[3].u_clb.q ),
    .S(\g_clb[3].u_clb.cfg[16] ),
    .X(\g_clb[3].u_clb.out ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_1 _005_ (.A0(\g_clb[2].u_clb.lut_out ),
    .A1(\g_clb[2].u_clb.q ),
    .S(\g_clb[2].u_clb.cfg[16] ),
    .X(\g_clb[2].u_clb.out ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_1 _006_ (.A0(\g_clb[1].u_clb.lut_out ),
    .A1(\g_clb[1].u_clb.q ),
    .S(\g_clb[1].u_clb.cfg[16] ),
    .X(\g_clb[1].u_clb.out ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_1 _007_ (.A0(\g_clb[0].u_clb.lut_out ),
    .A1(\g_clb[0].u_clb.q ),
    .S(\g_clb[0].u_clb.cfg[16] ),
    .X(\g_clb[0].u_clb.out ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_1 _008_ (.A0(\g_clb[0].u_clb.lut_out ),
    .A1(net46),
    .S(hold),
    .X(_003_),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_1 _009_ (.A0(\g_clb[1].u_clb.lut_out ),
    .A1(net45),
    .S(hold),
    .X(_002_),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_1 _010_ (.A0(\g_clb[2].u_clb.lut_out ),
    .A1(net44),
    .S(hold),
    .X(_001_),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_1 _011_ (.A0(\g_clb[3].u_clb.lut_out ),
    .A1(net43),
    .S(hold),
    .X(_000_),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _012_ (.D(cfg_d[0]),
    .GATE(net23),
    .RESET_B(net30),
    .Q(\g_clb[0].u_clb.cfg[0] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _013_ (.D(cfg_d[1]),
    .GATE(net23),
    .RESET_B(net30),
    .Q(\g_clb[0].u_clb.cfg[1] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _014_ (.D(cfg_d[2]),
    .GATE(net23),
    .RESET_B(net30),
    .Q(\g_clb[0].u_clb.cfg[2] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _015_ (.D(cfg_d[3]),
    .GATE(net23),
    .RESET_B(net30),
    .Q(\g_clb[0].u_clb.cfg[3] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _016_ (.D(cfg_d[4]),
    .GATE(net21),
    .RESET_B(net25),
    .Q(\g_clb[0].u_clb.cfg[4] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _017_ (.D(cfg_d[5]),
    .GATE(net21),
    .RESET_B(net25),
    .Q(\g_clb[0].u_clb.cfg[5] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _018_ (.D(cfg_d[6]),
    .GATE(net21),
    .RESET_B(net25),
    .Q(\g_clb[0].u_clb.cfg[6] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _019_ (.D(cfg_d[7]),
    .GATE(net21),
    .RESET_B(net25),
    .Q(\g_clb[0].u_clb.cfg[7] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _020_ (.D(cfg_d[8]),
    .GATE(net21),
    .RESET_B(net28),
    .Q(\g_clb[0].u_clb.cfg[8] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _021_ (.D(cfg_d[9]),
    .GATE(net21),
    .RESET_B(net28),
    .Q(\g_clb[0].u_clb.cfg[9] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _022_ (.D(cfg_d[10]),
    .GATE(net21),
    .RESET_B(net28),
    .Q(\g_clb[0].u_clb.cfg[10] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _023_ (.D(cfg_d[11]),
    .GATE(net21),
    .RESET_B(net28),
    .Q(\g_clb[0].u_clb.cfg[11] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _024_ (.D(cfg_d[12]),
    .GATE(net22),
    .RESET_B(net27),
    .Q(\g_clb[0].u_clb.cfg[12] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _025_ (.D(cfg_d[13]),
    .GATE(net22),
    .RESET_B(net27),
    .Q(\g_clb[0].u_clb.cfg[13] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _026_ (.D(cfg_d[14]),
    .GATE(net22),
    .RESET_B(net27),
    .Q(\g_clb[0].u_clb.cfg[14] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _027_ (.D(cfg_d[15]),
    .GATE(net22),
    .RESET_B(net27),
    .Q(\g_clb[0].u_clb.cfg[15] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _028_ (.D(cfg_d[16]),
    .GATE(net24),
    .RESET_B(net39),
    .Q(\g_clb[0].u_clb.cfg[16] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _029_ (.D(cfg_d[17]),
    .GATE(net24),
    .RESET_B(net35),
    .Q(\g_clb[0].u_clb.cfg[17] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _030_ (.D(cfg_d[18]),
    .GATE(net23),
    .RESET_B(net31),
    .Q(\g_clb[0].u_clb.cfg[18] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _031_ (.D(cfg_d[19]),
    .GATE(net24),
    .RESET_B(net35),
    .Q(\g_clb[0].u_clb.cfg[19] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _032_ (.D(cfg_d[20]),
    .GATE(net24),
    .RESET_B(net35),
    .Q(\g_clb[0].u_clb.cfg[20] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _033_ (.D(cfg_d[21]),
    .GATE(net24),
    .RESET_B(net36),
    .Q(\g_clb[0].u_clb.cfg[21] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _034_ (.D(cfg_d[22]),
    .GATE(net24),
    .RESET_B(net36),
    .Q(\g_clb[0].u_clb.cfg[22] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _035_ (.D(cfg_d[23]),
    .GATE(net24),
    .RESET_B(net39),
    .Q(\g_clb[0].u_clb.cfg[23] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _036_ (.D(cfg_d[24]),
    .GATE(cfg_we[0]),
    .RESET_B(net39),
    .Q(\g_clb[0].u_clb.cfg[24] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _037_ (.D(cfg_d[0]),
    .GATE(net18),
    .RESET_B(net31),
    .Q(\g_clb[1].u_clb.cfg[0] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _038_ (.D(cfg_d[1]),
    .GATE(net18),
    .RESET_B(net31),
    .Q(\g_clb[1].u_clb.cfg[1] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _039_ (.D(cfg_d[2]),
    .GATE(net18),
    .RESET_B(net31),
    .Q(\g_clb[1].u_clb.cfg[2] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _040_ (.D(cfg_d[3]),
    .GATE(net18),
    .RESET_B(net31),
    .Q(\g_clb[1].u_clb.cfg[3] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _041_ (.D(cfg_d[4]),
    .GATE(net17),
    .RESET_B(net26),
    .Q(\g_clb[1].u_clb.cfg[4] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _042_ (.D(cfg_d[5]),
    .GATE(net17),
    .RESET_B(net26),
    .Q(\g_clb[1].u_clb.cfg[5] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _043_ (.D(cfg_d[6]),
    .GATE(net17),
    .RESET_B(net26),
    .Q(\g_clb[1].u_clb.cfg[6] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _044_ (.D(cfg_d[7]),
    .GATE(net17),
    .RESET_B(net26),
    .Q(\g_clb[1].u_clb.cfg[7] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _045_ (.D(cfg_d[8]),
    .GATE(net17),
    .RESET_B(net27),
    .Q(\g_clb[1].u_clb.cfg[8] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _046_ (.D(cfg_d[9]),
    .GATE(net17),
    .RESET_B(net27),
    .Q(\g_clb[1].u_clb.cfg[9] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _047_ (.D(cfg_d[10]),
    .GATE(net17),
    .RESET_B(net27),
    .Q(\g_clb[1].u_clb.cfg[10] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _048_ (.D(cfg_d[11]),
    .GATE(net17),
    .RESET_B(net27),
    .Q(\g_clb[1].u_clb.cfg[11] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _049_ (.D(cfg_d[12]),
    .GATE(net18),
    .RESET_B(net32),
    .Q(\g_clb[1].u_clb.cfg[12] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _050_ (.D(cfg_d[13]),
    .GATE(net18),
    .RESET_B(net32),
    .Q(\g_clb[1].u_clb.cfg[13] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _051_ (.D(cfg_d[14]),
    .GATE(net18),
    .RESET_B(net32),
    .Q(\g_clb[1].u_clb.cfg[14] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _052_ (.D(cfg_d[15]),
    .GATE(net18),
    .RESET_B(net32),
    .Q(\g_clb[1].u_clb.cfg[15] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _053_ (.D(cfg_d[16]),
    .GATE(net19),
    .RESET_B(net39),
    .Q(\g_clb[1].u_clb.cfg[16] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _054_ (.D(cfg_d[17]),
    .GATE(net19),
    .RESET_B(net36),
    .Q(\g_clb[1].u_clb.cfg[17] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _055_ (.D(cfg_d[18]),
    .GATE(net19),
    .RESET_B(net38),
    .Q(\g_clb[1].u_clb.cfg[18] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _056_ (.D(cfg_d[19]),
    .GATE(net19),
    .RESET_B(net35),
    .Q(\g_clb[1].u_clb.cfg[19] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _057_ (.D(cfg_d[20]),
    .GATE(net19),
    .RESET_B(net35),
    .Q(\g_clb[1].u_clb.cfg[20] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _058_ (.D(cfg_d[21]),
    .GATE(net19),
    .RESET_B(net39),
    .Q(\g_clb[1].u_clb.cfg[21] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _059_ (.D(cfg_d[22]),
    .GATE(net19),
    .RESET_B(net39),
    .Q(\g_clb[1].u_clb.cfg[22] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _060_ (.D(cfg_d[23]),
    .GATE(net19),
    .RESET_B(net39),
    .Q(\g_clb[1].u_clb.cfg[23] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _061_ (.D(cfg_d[24]),
    .GATE(net20),
    .RESET_B(net39),
    .Q(\g_clb[1].u_clb.cfg[24] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _062_ (.D(cfg_d[0]),
    .GATE(net13),
    .RESET_B(net30),
    .Q(\g_clb[2].u_clb.cfg[0] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _063_ (.D(cfg_d[1]),
    .GATE(net15),
    .RESET_B(net30),
    .Q(\g_clb[2].u_clb.cfg[1] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _064_ (.D(cfg_d[2]),
    .GATE(net15),
    .RESET_B(net30),
    .Q(\g_clb[2].u_clb.cfg[2] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _065_ (.D(cfg_d[3]),
    .GATE(net15),
    .RESET_B(net30),
    .Q(\g_clb[2].u_clb.cfg[3] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _066_ (.D(cfg_d[4]),
    .GATE(net13),
    .RESET_B(net25),
    .Q(\g_clb[2].u_clb.cfg[4] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _067_ (.D(cfg_d[5]),
    .GATE(net13),
    .RESET_B(net25),
    .Q(\g_clb[2].u_clb.cfg[5] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _068_ (.D(cfg_d[6]),
    .GATE(net13),
    .RESET_B(net25),
    .Q(\g_clb[2].u_clb.cfg[6] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _069_ (.D(cfg_d[7]),
    .GATE(net13),
    .RESET_B(net25),
    .Q(\g_clb[2].u_clb.cfg[7] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _070_ (.D(cfg_d[8]),
    .GATE(net13),
    .RESET_B(net28),
    .Q(\g_clb[2].u_clb.cfg[8] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _071_ (.D(cfg_d[9]),
    .GATE(net13),
    .RESET_B(net28),
    .Q(\g_clb[2].u_clb.cfg[9] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _072_ (.D(cfg_d[10]),
    .GATE(net13),
    .RESET_B(net28),
    .Q(\g_clb[2].u_clb.cfg[10] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _073_ (.D(cfg_d[11]),
    .GATE(net14),
    .RESET_B(net28),
    .Q(\g_clb[2].u_clb.cfg[11] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _074_ (.D(cfg_d[12]),
    .GATE(net14),
    .RESET_B(net29),
    .Q(\g_clb[2].u_clb.cfg[12] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _075_ (.D(cfg_d[13]),
    .GATE(net14),
    .RESET_B(net32),
    .Q(\g_clb[2].u_clb.cfg[13] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _076_ (.D(cfg_d[14]),
    .GATE(net14),
    .RESET_B(net32),
    .Q(\g_clb[2].u_clb.cfg[14] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _077_ (.D(cfg_d[15]),
    .GATE(net14),
    .RESET_B(net32),
    .Q(\g_clb[2].u_clb.cfg[15] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _078_ (.D(cfg_d[16]),
    .GATE(net16),
    .RESET_B(net41),
    .Q(\g_clb[2].u_clb.cfg[16] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _079_ (.D(cfg_d[17]),
    .GATE(net15),
    .RESET_B(net35),
    .Q(\g_clb[2].u_clb.cfg[17] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _080_ (.D(cfg_d[18]),
    .GATE(net15),
    .RESET_B(net31),
    .Q(\g_clb[2].u_clb.cfg[18] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _081_ (.D(cfg_d[19]),
    .GATE(net16),
    .RESET_B(net41),
    .Q(\g_clb[2].u_clb.cfg[19] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _082_ (.D(cfg_d[20]),
    .GATE(net16),
    .RESET_B(net41),
    .Q(\g_clb[2].u_clb.cfg[20] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _083_ (.D(cfg_d[21]),
    .GATE(net16),
    .RESET_B(net36),
    .Q(\g_clb[2].u_clb.cfg[21] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _084_ (.D(cfg_d[22]),
    .GATE(net16),
    .RESET_B(net36),
    .Q(\g_clb[2].u_clb.cfg[22] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _085_ (.D(cfg_d[23]),
    .GATE(net16),
    .RESET_B(net40),
    .Q(\g_clb[2].u_clb.cfg[23] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _086_ (.D(cfg_d[24]),
    .GATE(net16),
    .RESET_B(net40),
    .Q(\g_clb[2].u_clb.cfg[24] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _087_ (.D(cfg_d[0]),
    .GATE(net9),
    .RESET_B(net32),
    .Q(\g_clb[3].u_clb.cfg[0] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _088_ (.D(cfg_d[1]),
    .GATE(net9),
    .RESET_B(net33),
    .Q(\g_clb[3].u_clb.cfg[1] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _089_ (.D(cfg_d[2]),
    .GATE(net9),
    .RESET_B(net33),
    .Q(\g_clb[3].u_clb.cfg[2] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _090_ (.D(cfg_d[3]),
    .GATE(net9),
    .RESET_B(net33),
    .Q(\g_clb[3].u_clb.cfg[3] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _091_ (.D(cfg_d[4]),
    .GATE(net10),
    .RESET_B(net37),
    .Q(\g_clb[3].u_clb.cfg[4] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _092_ (.D(cfg_d[5]),
    .GATE(net10),
    .RESET_B(net37),
    .Q(\g_clb[3].u_clb.cfg[5] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _093_ (.D(cfg_d[6]),
    .GATE(net10),
    .RESET_B(net37),
    .Q(\g_clb[3].u_clb.cfg[6] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _094_ (.D(cfg_d[7]),
    .GATE(net10),
    .RESET_B(net37),
    .Q(\g_clb[3].u_clb.cfg[7] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _095_ (.D(cfg_d[8]),
    .GATE(net9),
    .RESET_B(net37),
    .Q(\g_clb[3].u_clb.cfg[8] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _096_ (.D(cfg_d[9]),
    .GATE(net10),
    .RESET_B(net37),
    .Q(\g_clb[3].u_clb.cfg[9] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _097_ (.D(cfg_d[10]),
    .GATE(net11),
    .RESET_B(net37),
    .Q(\g_clb[3].u_clb.cfg[10] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _098_ (.D(cfg_d[11]),
    .GATE(net9),
    .RESET_B(net37),
    .Q(\g_clb[3].u_clb.cfg[11] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _099_ (.D(cfg_d[12]),
    .GATE(net9),
    .RESET_B(net33),
    .Q(\g_clb[3].u_clb.cfg[12] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _100_ (.D(cfg_d[13]),
    .GATE(net9),
    .RESET_B(net33),
    .Q(\g_clb[3].u_clb.cfg[13] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _101_ (.D(cfg_d[14]),
    .GATE(net10),
    .RESET_B(net33),
    .Q(\g_clb[3].u_clb.cfg[14] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _102_ (.D(cfg_d[15]),
    .GATE(net10),
    .RESET_B(net33),
    .Q(\g_clb[3].u_clb.cfg[15] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _103_ (.D(cfg_d[16]),
    .GATE(net12),
    .RESET_B(net41),
    .Q(\g_clb[3].u_clb.cfg[16] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _104_ (.D(cfg_d[17]),
    .GATE(net12),
    .RESET_B(net41),
    .Q(\g_clb[3].u_clb.cfg[17] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _105_ (.D(cfg_d[18]),
    .GATE(net12),
    .RESET_B(net41),
    .Q(\g_clb[3].u_clb.cfg[18] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _106_ (.D(cfg_d[19]),
    .GATE(net11),
    .RESET_B(net35),
    .Q(\g_clb[3].u_clb.cfg[19] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _107_ (.D(cfg_d[20]),
    .GATE(net11),
    .RESET_B(net35),
    .Q(\g_clb[3].u_clb.cfg[20] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _108_ (.D(cfg_d[21]),
    .GATE(net12),
    .RESET_B(net38),
    .Q(\g_clb[3].u_clb.cfg[21] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _109_ (.D(cfg_d[22]),
    .GATE(net12),
    .RESET_B(net38),
    .Q(\g_clb[3].u_clb.cfg[22] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _110_ (.D(cfg_d[23]),
    .GATE(net12),
    .RESET_B(net40),
    .Q(\g_clb[3].u_clb.cfg[23] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhrq_1 _111_ (.D(cfg_d[24]),
    .GATE(net12),
    .RESET_B(net40),
    .Q(\g_clb[3].u_clb.cfg[24] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dfrbpq_1 _112_ (.RESET_B(rst_n),
    .VSS(VGND),
    .VDD(VPWR),
    .D(_000_),
    .Q(\g_clb[3].u_clb.q ),
    .CLK(clk));
 sg13cmos5l_dfrbpq_1 _113_ (.RESET_B(rst_n),
    .VSS(VGND),
    .VDD(VPWR),
    .D(_001_),
    .Q(\g_clb[2].u_clb.q ),
    .CLK(clk));
 sg13cmos5l_dfrbpq_1 _114_ (.RESET_B(rst_n),
    .VSS(VGND),
    .VDD(VPWR),
    .D(_002_),
    .Q(\g_clb[1].u_clb.q ),
    .CLK(clk));
 sg13cmos5l_dfrbpq_1 _115_ (.RESET_B(rst_n),
    .VSS(VGND),
    .VDD(VPWR),
    .D(_003_),
    .Q(\g_clb[0].u_clb.q ),
    .CLK(clk));
 sg13cmos5l_buf_1 _116_ (.A(\g_clb[0].u_clb.out ),
    .X(net1),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 _117_ (.A(\g_clb[1].u_clb.out ),
    .X(net2),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 _118_ (.A(\g_clb[2].u_clb.out ),
    .X(net3),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 _119_ (.A(\g_clb[3].u_clb.out ),
    .X(net4),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 _120_ (.A(\g_clb[0].u_clb.q ),
    .X(net5),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 _121_ (.A(\g_clb[1].u_clb.q ),
    .X(net6),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 _122_ (.A(\g_clb[2].u_clb.q ),
    .X(net7),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 _123_ (.A(\g_clb[3].u_clb.q ),
    .X(net8),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout10 (.A(net11),
    .X(net10),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout11 (.A(net12),
    .X(net11),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout12 (.A(cfg_we[3]),
    .X(net12),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout13 (.A(net15),
    .X(net13),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout14 (.A(net15),
    .X(net14),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout15 (.A(net16),
    .X(net15),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout16 (.A(cfg_we[2]),
    .X(net16),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout17 (.A(net20),
    .X(net17),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout18 (.A(net20),
    .X(net18),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout19 (.A(net20),
    .X(net19),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout20 (.A(cfg_we[1]),
    .X(net20),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout21 (.A(net23),
    .X(net21),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout22 (.A(net23),
    .X(net22),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout23 (.A(net24),
    .X(net23),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout24 (.A(cfg_we[0]),
    .X(net24),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout25 (.A(net29),
    .X(net25),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout26 (.A(net29),
    .X(net26),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout27 (.A(net29),
    .X(net27),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout28 (.A(net29),
    .X(net28),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout29 (.A(net42),
    .X(net29),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout30 (.A(net34),
    .X(net30),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout31 (.A(net34),
    .X(net31),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout32 (.A(net34),
    .X(net32),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout33 (.A(net34),
    .X(net33),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout34 (.A(net42),
    .X(net34),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout35 (.A(net38),
    .X(net35),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout36 (.A(net38),
    .X(net36),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout37 (.A(net38),
    .X(net37),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout38 (.A(net42),
    .X(net38),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout39 (.A(net41),
    .X(net39),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout40 (.A(net41),
    .X(net40),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout41 (.A(net42),
    .X(net41),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout42 (.A(cfg_clr_n),
    .X(net42),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout9 (.A(net10),
    .X(net9),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[0].u_clb.g_in[0].u_mux.u_mux  (.S0(\g_clb[0].u_clb.cfg[17] ),
    .A0(u[0]),
    .A1(u[4]),
    .A2(qx[0]),
    .A3(\g_clb[0].u_clb.q ),
    .S1(\g_clb[0].u_clb.cfg[18] ),
    .X(\g_clb[0].u_clb.g_in[0].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[0].u_clb.g_in[1].u_mux.u_mux  (.S0(\g_clb[0].u_clb.cfg[19] ),
    .A0(u[1]),
    .A1(u[5]),
    .A2(qx[1]),
    .A3(qx[0]),
    .S1(\g_clb[0].u_clb.cfg[20] ),
    .X(\g_clb[0].u_clb.g_in[1].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[0].u_clb.g_in[2].u_mux.u_mux  (.S0(\g_clb[0].u_clb.cfg[21] ),
    .A0(u[2]),
    .A1(u[6]),
    .A2(qx[2]),
    .A3(qx[1]),
    .S1(\g_clb[0].u_clb.cfg[22] ),
    .X(\g_clb[0].u_clb.g_in[2].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[0].u_clb.g_in[3].u_mux.u_mux  (.S0(\g_clb[0].u_clb.cfg[23] ),
    .A0(u[3]),
    .A1(u[7]),
    .A2(qx[3]),
    .A3(qx[2]),
    .S1(\g_clb[0].u_clb.cfg[24] ),
    .X(\g_clb[0].u_clb.g_in[3].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[0].u_clb.g_lut[0].u_mux.u_mux  (.S0(\g_clb[0].u_clb.g_in[0].u_mux.x ),
    .A0(\g_clb[0].u_clb.cfg[0] ),
    .A1(\g_clb[0].u_clb.cfg[1] ),
    .A2(\g_clb[0].u_clb.cfg[2] ),
    .A3(\g_clb[0].u_clb.cfg[3] ),
    .S1(\g_clb[0].u_clb.g_in[1].u_mux.x ),
    .X(\g_clb[0].u_clb.g_lut[0].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[0].u_clb.g_lut[1].u_mux.u_mux  (.S0(\g_clb[0].u_clb.g_in[0].u_mux.x ),
    .A0(\g_clb[0].u_clb.cfg[4] ),
    .A1(\g_clb[0].u_clb.cfg[5] ),
    .A2(\g_clb[0].u_clb.cfg[6] ),
    .A3(\g_clb[0].u_clb.cfg[7] ),
    .S1(\g_clb[0].u_clb.g_in[1].u_mux.x ),
    .X(\g_clb[0].u_clb.g_lut[1].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[0].u_clb.g_lut[2].u_mux.u_mux  (.S0(\g_clb[0].u_clb.g_in[0].u_mux.x ),
    .A0(\g_clb[0].u_clb.cfg[8] ),
    .A1(\g_clb[0].u_clb.cfg[9] ),
    .A2(\g_clb[0].u_clb.cfg[10] ),
    .A3(\g_clb[0].u_clb.cfg[11] ),
    .S1(\g_clb[0].u_clb.g_in[1].u_mux.x ),
    .X(\g_clb[0].u_clb.g_lut[2].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[0].u_clb.g_lut[3].u_mux.u_mux  (.S0(\g_clb[0].u_clb.g_in[0].u_mux.x ),
    .A0(\g_clb[0].u_clb.cfg[12] ),
    .A1(\g_clb[0].u_clb.cfg[13] ),
    .A2(\g_clb[0].u_clb.cfg[14] ),
    .A3(\g_clb[0].u_clb.cfg[15] ),
    .S1(\g_clb[0].u_clb.g_in[1].u_mux.x ),
    .X(\g_clb[0].u_clb.g_lut[3].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[0].u_clb.u_lut_mux.u_mux  (.S0(\g_clb[0].u_clb.g_in[2].u_mux.x ),
    .A0(\g_clb[0].u_clb.g_lut[0].u_mux.x ),
    .A1(\g_clb[0].u_clb.g_lut[1].u_mux.x ),
    .A2(\g_clb[0].u_clb.g_lut[2].u_mux.x ),
    .A3(\g_clb[0].u_clb.g_lut[3].u_mux.x ),
    .S1(\g_clb[0].u_clb.g_in[3].u_mux.x ),
    .X(\g_clb[0].u_clb.lut_out ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[1].u_clb.g_in[0].u_mux.u_mux  (.S0(\g_clb[1].u_clb.cfg[17] ),
    .A0(u[1]),
    .A1(u[5]),
    .A2(\g_clb[0].u_clb.out ),
    .A3(\g_clb[1].u_clb.q ),
    .S1(\g_clb[1].u_clb.cfg[18] ),
    .X(\g_clb[1].u_clb.g_in[0].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[1].u_clb.g_in[1].u_mux.u_mux  (.S0(\g_clb[1].u_clb.cfg[19] ),
    .A0(u[2]),
    .A1(u[6]),
    .A2(qx[0]),
    .A3(\g_clb[0].u_clb.q ),
    .S1(\g_clb[1].u_clb.cfg[20] ),
    .X(\g_clb[1].u_clb.g_in[1].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[1].u_clb.g_in[2].u_mux.u_mux  (.S0(\g_clb[1].u_clb.cfg[21] ),
    .A0(u[3]),
    .A1(u[7]),
    .A2(qx[1]),
    .A3(qx[0]),
    .S1(\g_clb[1].u_clb.cfg[22] ),
    .X(\g_clb[1].u_clb.g_in[2].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[1].u_clb.g_in[3].u_mux.u_mux  (.S0(\g_clb[1].u_clb.cfg[23] ),
    .A0(u[4]),
    .A1(u[0]),
    .A2(qx[2]),
    .A3(qx[1]),
    .S1(\g_clb[1].u_clb.cfg[24] ),
    .X(\g_clb[1].u_clb.g_in[3].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[1].u_clb.g_lut[0].u_mux.u_mux  (.S0(\g_clb[1].u_clb.g_in[0].u_mux.x ),
    .A0(\g_clb[1].u_clb.cfg[0] ),
    .A1(\g_clb[1].u_clb.cfg[1] ),
    .A2(\g_clb[1].u_clb.cfg[2] ),
    .A3(\g_clb[1].u_clb.cfg[3] ),
    .S1(\g_clb[1].u_clb.g_in[1].u_mux.x ),
    .X(\g_clb[1].u_clb.g_lut[0].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[1].u_clb.g_lut[1].u_mux.u_mux  (.S0(\g_clb[1].u_clb.g_in[0].u_mux.x ),
    .A0(\g_clb[1].u_clb.cfg[4] ),
    .A1(\g_clb[1].u_clb.cfg[5] ),
    .A2(\g_clb[1].u_clb.cfg[6] ),
    .A3(\g_clb[1].u_clb.cfg[7] ),
    .S1(\g_clb[1].u_clb.g_in[1].u_mux.x ),
    .X(\g_clb[1].u_clb.g_lut[1].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[1].u_clb.g_lut[2].u_mux.u_mux  (.S0(\g_clb[1].u_clb.g_in[0].u_mux.x ),
    .A0(\g_clb[1].u_clb.cfg[8] ),
    .A1(\g_clb[1].u_clb.cfg[9] ),
    .A2(\g_clb[1].u_clb.cfg[10] ),
    .A3(\g_clb[1].u_clb.cfg[11] ),
    .S1(\g_clb[1].u_clb.g_in[1].u_mux.x ),
    .X(\g_clb[1].u_clb.g_lut[2].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[1].u_clb.g_lut[3].u_mux.u_mux  (.S0(\g_clb[1].u_clb.g_in[0].u_mux.x ),
    .A0(\g_clb[1].u_clb.cfg[12] ),
    .A1(\g_clb[1].u_clb.cfg[13] ),
    .A2(\g_clb[1].u_clb.cfg[14] ),
    .A3(\g_clb[1].u_clb.cfg[15] ),
    .S1(\g_clb[1].u_clb.g_in[1].u_mux.x ),
    .X(\g_clb[1].u_clb.g_lut[3].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[1].u_clb.u_lut_mux.u_mux  (.S0(\g_clb[1].u_clb.g_in[2].u_mux.x ),
    .A0(\g_clb[1].u_clb.g_lut[0].u_mux.x ),
    .A1(\g_clb[1].u_clb.g_lut[1].u_mux.x ),
    .A2(\g_clb[1].u_clb.g_lut[2].u_mux.x ),
    .A3(\g_clb[1].u_clb.g_lut[3].u_mux.x ),
    .S1(\g_clb[1].u_clb.g_in[3].u_mux.x ),
    .X(\g_clb[1].u_clb.lut_out ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[2].u_clb.g_in[0].u_mux.u_mux  (.S0(\g_clb[2].u_clb.cfg[17] ),
    .A0(u[2]),
    .A1(u[6]),
    .A2(\g_clb[1].u_clb.out ),
    .A3(\g_clb[2].u_clb.q ),
    .S1(\g_clb[2].u_clb.cfg[18] ),
    .X(\g_clb[2].u_clb.g_in[0].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[2].u_clb.g_in[1].u_mux.u_mux  (.S0(\g_clb[2].u_clb.cfg[19] ),
    .A0(u[3]),
    .A1(u[7]),
    .A2(\g_clb[0].u_clb.out ),
    .A3(\g_clb[1].u_clb.q ),
    .S1(\g_clb[2].u_clb.cfg[20] ),
    .X(\g_clb[2].u_clb.g_in[1].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[2].u_clb.g_in[2].u_mux.u_mux  (.S0(\g_clb[2].u_clb.cfg[21] ),
    .A0(u[4]),
    .A1(u[0]),
    .A2(qx[0]),
    .A3(\g_clb[0].u_clb.q ),
    .S1(\g_clb[2].u_clb.cfg[22] ),
    .X(\g_clb[2].u_clb.g_in[2].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[2].u_clb.g_in[3].u_mux.u_mux  (.S0(\g_clb[2].u_clb.cfg[23] ),
    .A0(u[5]),
    .A1(u[1]),
    .A2(qx[1]),
    .A3(qx[0]),
    .S1(\g_clb[2].u_clb.cfg[24] ),
    .X(\g_clb[2].u_clb.g_in[3].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[2].u_clb.g_lut[0].u_mux.u_mux  (.S0(\g_clb[2].u_clb.g_in[0].u_mux.x ),
    .A0(\g_clb[2].u_clb.cfg[0] ),
    .A1(\g_clb[2].u_clb.cfg[1] ),
    .A2(\g_clb[2].u_clb.cfg[2] ),
    .A3(\g_clb[2].u_clb.cfg[3] ),
    .S1(\g_clb[2].u_clb.g_in[1].u_mux.x ),
    .X(\g_clb[2].u_clb.g_lut[0].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[2].u_clb.g_lut[1].u_mux.u_mux  (.S0(\g_clb[2].u_clb.g_in[0].u_mux.x ),
    .A0(\g_clb[2].u_clb.cfg[4] ),
    .A1(\g_clb[2].u_clb.cfg[5] ),
    .A2(\g_clb[2].u_clb.cfg[6] ),
    .A3(\g_clb[2].u_clb.cfg[7] ),
    .S1(\g_clb[2].u_clb.g_in[1].u_mux.x ),
    .X(\g_clb[2].u_clb.g_lut[1].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[2].u_clb.g_lut[2].u_mux.u_mux  (.S0(\g_clb[2].u_clb.g_in[0].u_mux.x ),
    .A0(\g_clb[2].u_clb.cfg[8] ),
    .A1(\g_clb[2].u_clb.cfg[9] ),
    .A2(\g_clb[2].u_clb.cfg[10] ),
    .A3(\g_clb[2].u_clb.cfg[11] ),
    .S1(\g_clb[2].u_clb.g_in[1].u_mux.x ),
    .X(\g_clb[2].u_clb.g_lut[2].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[2].u_clb.g_lut[3].u_mux.u_mux  (.S0(\g_clb[2].u_clb.g_in[0].u_mux.x ),
    .A0(\g_clb[2].u_clb.cfg[12] ),
    .A1(\g_clb[2].u_clb.cfg[13] ),
    .A2(\g_clb[2].u_clb.cfg[14] ),
    .A3(\g_clb[2].u_clb.cfg[15] ),
    .S1(\g_clb[2].u_clb.g_in[1].u_mux.x ),
    .X(\g_clb[2].u_clb.g_lut[3].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[2].u_clb.u_lut_mux.u_mux  (.S0(\g_clb[2].u_clb.g_in[2].u_mux.x ),
    .A0(\g_clb[2].u_clb.g_lut[0].u_mux.x ),
    .A1(\g_clb[2].u_clb.g_lut[1].u_mux.x ),
    .A2(\g_clb[2].u_clb.g_lut[2].u_mux.x ),
    .A3(\g_clb[2].u_clb.g_lut[3].u_mux.x ),
    .S1(\g_clb[2].u_clb.g_in[3].u_mux.x ),
    .X(\g_clb[2].u_clb.lut_out ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[3].u_clb.g_in[0].u_mux.u_mux  (.S0(\g_clb[3].u_clb.cfg[17] ),
    .A0(u[3]),
    .A1(u[7]),
    .A2(\g_clb[2].u_clb.out ),
    .A3(\g_clb[3].u_clb.q ),
    .S1(\g_clb[3].u_clb.cfg[18] ),
    .X(\g_clb[3].u_clb.g_in[0].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[3].u_clb.g_in[1].u_mux.u_mux  (.S0(\g_clb[3].u_clb.cfg[19] ),
    .A0(u[4]),
    .A1(u[0]),
    .A2(\g_clb[1].u_clb.out ),
    .A3(\g_clb[2].u_clb.q ),
    .S1(\g_clb[3].u_clb.cfg[20] ),
    .X(\g_clb[3].u_clb.g_in[1].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[3].u_clb.g_in[2].u_mux.u_mux  (.S0(\g_clb[3].u_clb.cfg[21] ),
    .A0(u[5]),
    .A1(u[1]),
    .A2(\g_clb[0].u_clb.out ),
    .A3(\g_clb[1].u_clb.q ),
    .S1(\g_clb[3].u_clb.cfg[22] ),
    .X(\g_clb[3].u_clb.g_in[2].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[3].u_clb.g_in[3].u_mux.u_mux  (.S0(\g_clb[3].u_clb.cfg[23] ),
    .A0(u[6]),
    .A1(u[2]),
    .A2(qx[0]),
    .A3(\g_clb[0].u_clb.q ),
    .S1(\g_clb[3].u_clb.cfg[24] ),
    .X(\g_clb[3].u_clb.g_in[3].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[3].u_clb.g_lut[0].u_mux.u_mux  (.S0(\g_clb[3].u_clb.g_in[0].u_mux.x ),
    .A0(\g_clb[3].u_clb.cfg[0] ),
    .A1(\g_clb[3].u_clb.cfg[1] ),
    .A2(\g_clb[3].u_clb.cfg[2] ),
    .A3(\g_clb[3].u_clb.cfg[3] ),
    .S1(\g_clb[3].u_clb.g_in[1].u_mux.x ),
    .X(\g_clb[3].u_clb.g_lut[0].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[3].u_clb.g_lut[1].u_mux.u_mux  (.S0(\g_clb[3].u_clb.g_in[0].u_mux.x ),
    .A0(\g_clb[3].u_clb.cfg[4] ),
    .A1(\g_clb[3].u_clb.cfg[5] ),
    .A2(\g_clb[3].u_clb.cfg[6] ),
    .A3(\g_clb[3].u_clb.cfg[7] ),
    .S1(\g_clb[3].u_clb.g_in[1].u_mux.x ),
    .X(\g_clb[3].u_clb.g_lut[1].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[3].u_clb.g_lut[2].u_mux.u_mux  (.S0(\g_clb[3].u_clb.g_in[0].u_mux.x ),
    .A0(\g_clb[3].u_clb.cfg[8] ),
    .A1(\g_clb[3].u_clb.cfg[9] ),
    .A2(\g_clb[3].u_clb.cfg[10] ),
    .A3(\g_clb[3].u_clb.cfg[11] ),
    .S1(\g_clb[3].u_clb.g_in[1].u_mux.x ),
    .X(\g_clb[3].u_clb.g_lut[2].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[3].u_clb.g_lut[3].u_mux.u_mux  (.S0(\g_clb[3].u_clb.g_in[0].u_mux.x ),
    .A0(\g_clb[3].u_clb.cfg[12] ),
    .A1(\g_clb[3].u_clb.cfg[13] ),
    .A2(\g_clb[3].u_clb.cfg[14] ),
    .A3(\g_clb[3].u_clb.cfg[15] ),
    .S1(\g_clb[3].u_clb.g_in[1].u_mux.x ),
    .X(\g_clb[3].u_clb.g_lut[3].u_mux.x ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[3].u_clb.u_lut_mux.u_mux  (.S0(\g_clb[3].u_clb.g_in[2].u_mux.x ),
    .A0(\g_clb[3].u_clb.g_lut[0].u_mux.x ),
    .A1(\g_clb[3].u_clb.g_lut[1].u_mux.x ),
    .A2(\g_clb[3].u_clb.g_lut[2].u_mux.x ),
    .A3(\g_clb[3].u_clb.g_lut[3].u_mux.x ),
    .S1(\g_clb[3].u_clb.g_in[3].u_mux.x ),
    .X(\g_clb[3].u_clb.lut_out ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlygate4sd3_1 hold43 (.A(\g_clb[3].u_clb.q ),
    .VDD(VPWR),
    .VSS(VGND),
    .X(net43));
 sg13cmos5l_dlygate4sd3_1 hold44 (.A(\g_clb[2].u_clb.q ),
    .VDD(VPWR),
    .VSS(VGND),
    .X(net44));
 sg13cmos5l_dlygate4sd3_1 hold45 (.A(\g_clb[1].u_clb.q ),
    .VDD(VPWR),
    .VSS(VGND),
    .X(net45));
 sg13cmos5l_dlygate4sd3_1 hold46 (.A(\g_clb[0].u_clb.q ),
    .VDD(VPWR),
    .VSS(VGND),
    .X(net46));
 sg13cmos5l_buf_1 output1 (.A(net1),
    .X(out[0]),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 output2 (.A(net2),
    .X(out[1]),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 output3 (.A(net3),
    .X(out[2]),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 output4 (.A(net4),
    .X(out[3]),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 output5 (.A(net5),
    .X(q[0]),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 output6 (.A(net6),
    .X(q[1]),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 output7 (.A(net7),
    .X(q[2]),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 output8 (.A(net8),
    .X(q[3]),
    .VDD(VPWR),
    .VSS(VGND));
endmodule
