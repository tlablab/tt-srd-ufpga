module tlablab_ufpga_clb (cfg_we,
    clk,
    hold,
    out,
    q,
    rst_n,
    VPWR,
    VGND,
    cfg_d,
    in);
 input cfg_we;
 input clk;
 input hold;
 output out;
 output q;
 input rst_n;
 inout VPWR;
 inout VGND;
 input [16:0] cfg_d;
 input [3:0] in;

 wire _00_;
 wire _01_;
 wire _02_;
 wire _03_;
 wire _04_;
 wire _05_;
 wire _06_;
 wire _07_;
 wire _08_;
 wire _09_;
 wire _10_;
 wire \cfg[0] ;
 wire \cfg[10] ;
 wire \cfg[11] ;
 wire \cfg[12] ;
 wire \cfg[13] ;
 wire \cfg[14] ;
 wire \cfg[15] ;
 wire \cfg[16] ;
 wire \cfg[1] ;
 wire \cfg[2] ;
 wire \cfg[3] ;
 wire \cfg[4] ;
 wire \cfg[5] ;
 wire \cfg[6] ;
 wire \cfg[7] ;
 wire \cfg[8] ;
 wire \cfg[9] ;
 wire net1;
 wire net2;
 wire net3;
 wire net4;
 wire net5;

 sg13cmos5l_decap_8 FILLER_0_0 (.VDD(VPWR),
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
 sg13cmos5l_fill_1 FILLER_0_63 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_0_7 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_10_40 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_10_42 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_10_60 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_11_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_11_19 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_11_37 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_11_41 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_11_59 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_11_63 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_1_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_1_14 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_1_21 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_1_28 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_1_35 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_1_42 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_1_61 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_1_63 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_1_7 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_2_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_2_14 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_2_18 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_2_58 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_2_62 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_2_7 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_3_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_3_61 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_3_63 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_4_29 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_4_36 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_4_57 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_5_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_5_14 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_5_16 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_5_34 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_5_41 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_5_60 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_5_7 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_6_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_6_28 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_6_60 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_6_7 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_7_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_7_21 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_7_62 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_8_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_8_4 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_9_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_9_2 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_9_37 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_9_44 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_9_62 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_16 _11_ (.X(_01_),
    .A(in[2]),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 _12_ (.S0(_01_),
    .A0(\cfg[0] ),
    .A1(\cfg[4] ),
    .A2(\cfg[1] ),
    .A3(\cfg[5] ),
    .S1(in[0]),
    .X(_02_),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_1 _13_ (.A0(_10_),
    .A1(net5),
    .S(hold),
    .X(_00_),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_1 _14_ (.A0(_10_),
    .A1(net2),
    .S(\cfg[16] ),
    .X(net1),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 _15_ (.S0(_01_),
    .A0(\cfg[2] ),
    .A1(\cfg[6] ),
    .A2(\cfg[3] ),
    .A3(\cfg[7] ),
    .S1(in[0]),
    .X(_03_),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_1 _16_ (.A0(_02_),
    .A1(_03_),
    .S(in[1]),
    .X(_04_),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_1 _17_ (.A0(\cfg[8] ),
    .A1(\cfg[12] ),
    .S(_01_),
    .X(_05_),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_1 _18_ (.A0(\cfg[10] ),
    .A1(\cfg[14] ),
    .S(_01_),
    .X(_06_),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_1 _19_ (.A0(\cfg[9] ),
    .A1(\cfg[13] ),
    .S(_01_),
    .X(_07_),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_1 _20_ (.A0(\cfg[11] ),
    .A1(\cfg[15] ),
    .S(_01_),
    .X(_08_),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 _21_ (.S0(in[1]),
    .A0(_05_),
    .A1(_06_),
    .A2(_07_),
    .A3(_08_),
    .S1(in[0]),
    .X(_09_),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_1 _22_ (.A0(_04_),
    .A1(_09_),
    .S(in[3]),
    .X(_10_),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhq_1 _23_ (.D(cfg_d[0]),
    .GATE(net4),
    .Q(\cfg[0] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhq_1 _24_ (.D(cfg_d[1]),
    .GATE(net4),
    .Q(\cfg[1] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhq_1 _25_ (.D(cfg_d[2]),
    .GATE(net3),
    .Q(\cfg[2] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhq_1 _26_ (.D(cfg_d[3]),
    .GATE(net3),
    .Q(\cfg[3] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhq_1 _27_ (.D(cfg_d[4]),
    .GATE(net4),
    .Q(\cfg[4] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhq_1 _28_ (.D(cfg_d[5]),
    .GATE(net4),
    .Q(\cfg[5] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhq_1 _29_ (.D(cfg_d[6]),
    .GATE(net3),
    .Q(\cfg[6] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhq_1 _30_ (.D(cfg_d[7]),
    .GATE(net3),
    .Q(\cfg[7] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhq_1 _31_ (.D(cfg_d[8]),
    .GATE(net4),
    .Q(\cfg[8] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhq_1 _32_ (.D(cfg_d[9]),
    .GATE(net4),
    .Q(\cfg[9] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhq_1 _33_ (.D(cfg_d[10]),
    .GATE(net3),
    .Q(\cfg[10] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhq_1 _34_ (.D(cfg_d[11]),
    .GATE(net3),
    .Q(\cfg[11] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhq_1 _35_ (.D(cfg_d[12]),
    .GATE(net4),
    .Q(\cfg[12] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhq_1 _36_ (.D(cfg_d[13]),
    .GATE(net4),
    .Q(\cfg[13] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhq_1 _37_ (.D(cfg_d[14]),
    .GATE(net3),
    .Q(\cfg[14] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhq_1 _38_ (.D(cfg_d[15]),
    .GATE(cfg_we),
    .Q(\cfg[15] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlhq_1 _39_ (.D(cfg_d[16]),
    .GATE(net3),
    .Q(\cfg[16] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dfrbpq_1 _40_ (.RESET_B(rst_n),
    .VSS(VGND),
    .VDD(VPWR),
    .D(_00_),
    .Q(net2),
    .CLK(clk));
 sg13cmos5l_buf_1 fanout3 (.A(cfg_we),
    .X(net3),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 fanout4 (.A(cfg_we),
    .X(net4),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dlygate4sd3_1 hold5 (.A(net2),
    .VDD(VPWR),
    .VSS(VGND),
    .X(net5));
 sg13cmos5l_buf_1 output1 (.A(net1),
    .X(out),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 output2 (.A(net2),
    .X(q),
    .VDD(VPWR),
    .VSS(VGND));
endmodule
