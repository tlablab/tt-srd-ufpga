module tlablab_ufpga_clb (clk,
    d8,
    out,
    q,
    row_n,
    rst_n,
    VPWR,
    VGND,
    c,
    d,
    r,
    u,
    word_n);
 input clk;
 input d8;
 output out;
 output q;
 input row_n;
 input rst_n;
 inout VPWR;
 inout VGND;
 input [3:0] c;
 input [7:0] d;
 input [2:0] r;
 input [7:0] u;
 input [2:0] word_n;

 wire in0_bl;
 wire in1_bl;
 wire \in[0] ;
 wire \in[1] ;
 wire \in[2] ;
 wire \in[3] ;
 wire \in_b[0] ;
 wire \in_b[1] ;
 wire \in_b[2] ;
 wire \in_b[3] ;
 wire lut_out;
 wire \quarter[0] ;
 wire \quarter[1] ;
 wire \quarter[2] ;
 wire \quarter[3] ;
 wire \wl[0] ;
 wire \wl[1] ;
 wire \wl[2] ;
 wire \wlb_a[0] ;
 wire \wlb_a[1] ;
 wire \wlb_a[2] ;
 wire \wlb_b[0] ;
 wire \wlb_b[1] ;
 wire \wlb_b[2] ;

 sg13cmos5l_fill_1 FILLER_1_46 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dfrbpq_1 u_ff (.RESET_B(rst_n),
    .VSS(VGND),
    .VDD(VPWR),
    .D(lut_out),
    .Q(q),
    .CLK(clk));
 tlablab_ufpga_imux4 u_imux0 (.A0(u[0]),
    .A1(u[1]),
    .A2(c[0]),
    .A3(q),
    .VDD(VPWR),
    .VSS(VGND),
    .WL(\wl[2] ),
    .WLB(\wlb_a[2] ),
    .Y(\in[0] ),
    .YB(\in_b[0] ));
 tlablab_ufpga_imux4 u_imux1 (.A0(u[2]),
    .A1(u[3]),
    .A2(c[1]),
    .A3(r[0]),
    .VDD(VPWR),
    .VSS(VGND),
    .WL(\wl[2] ),
    .WLB(\wlb_a[2] ),
    .Y(\in[1] ),
    .YB(\in_b[1] ));
 tlablab_ufpga_imux4 u_imux2 (.A0(u[4]),
    .A1(u[5]),
    .A2(c[2]),
    .A3(r[1]),
    .VDD(VPWR),
    .VSS(VGND),
    .WL(\wl[2] ),
    .WLB(\wlb_b[2] ),
    .Y(\in[2] ),
    .YB(\in_b[2] ));
 tlablab_ufpga_imux4 u_imux3 (.A0(u[6]),
    .A1(u[7]),
    .A2(c[3]),
    .A3(r[2]),
    .VDD(VPWR),
    .VSS(VGND),
    .WL(\wl[2] ),
    .WLB(\wlb_a[2] ),
    .Y(\in[3] ),
    .YB(\in_b[3] ));
 sg13cmos5l_inv_1 u_in0b (.VDD(VPWR),
    .Y(in0_bl),
    .A(\in[0] ),
    .VSS(VGND));
 sg13cmos5l_inv_1 u_in1b (.VDD(VPWR),
    .Y(in1_bl),
    .A(\in[1] ),
    .VSS(VGND));
 tlablab_ufpga_lut8 u_lut_hi (.BL0(d[4]),
    .BL1(d[6]),
    .BL2(d[5]),
    .BL3(d[7]),
    .O0(\quarter[3] ),
    .O1(\quarter[2] ),
    .S0(\in[1] ),
    .S0B(\in_b[1] ),
    .S1(\in[0] ),
    .S1B(\in_b[0] ),
    .VDD(VPWR),
    .VSS(VGND),
    .WL0(\wl[1] ),
    .WL1(\wl[0] ),
    .WLB0(\wlb_a[1] ),
    .WLB1(\wlb_a[0] ));
 tlablab_ufpga_lut8 u_lut_lo (.BL0(d[0]),
    .BL1(d[2]),
    .BL2(d[1]),
    .BL3(d[3]),
    .O0(\quarter[1] ),
    .O1(\quarter[0] ),
    .S0(\in[1] ),
    .S0B(in1_bl),
    .S1(\in[0] ),
    .S1B(in0_bl),
    .VDD(VPWR),
    .VSS(VGND),
    .WL0(\wl[1] ),
    .WL1(\wl[0] ),
    .WLB0(\wlb_b[1] ),
    .WLB1(\wlb_b[0] ));
 tlablab_ufpga_mux4i u_lutmux (.A0(\quarter[1] ),
    .A1(\quarter[0] ),
    .A2(\quarter[3] ),
    .A3(\quarter[2] ),
    .S0(\in_b[2] ),
    .S0B(\in[2] ),
    .S1(\in[3] ),
    .S1B(\in_b[3] ),
    .VDD(VPWR),
    .VSS(VGND),
    .Y(lut_out));
 tlablab_ufpga_omux2 u_omux (.A0(lut_out),
    .A1(q),
    .BL(d8),
    .VDD(VPWR),
    .VSS(VGND),
    .WL(\wl[1] ),
    .WLB(\wlb_b[1] ),
    .X(out));
 sg13cmos5l_nor2_1 u_wl0 (.A(row_n),
    .B(word_n[0]),
    .Y(\wl[0] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_nor2_1 u_wl1 (.A(row_n),
    .B(word_n[1]),
    .Y(\wl[1] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_nor2_1 u_wl2 (.A(row_n),
    .B(word_n[2]),
    .Y(\wl[2] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_inv_1 u_wlb0a (.VDD(VPWR),
    .Y(\wlb_a[0] ),
    .A(\wl[0] ),
    .VSS(VGND));
 sg13cmos5l_inv_1 u_wlb0b (.VDD(VPWR),
    .Y(\wlb_b[0] ),
    .A(\wl[0] ),
    .VSS(VGND));
 sg13cmos5l_inv_1 u_wlb1a (.VDD(VPWR),
    .Y(\wlb_a[1] ),
    .A(\wl[1] ),
    .VSS(VGND));
 sg13cmos5l_inv_1 u_wlb1b (.VDD(VPWR),
    .Y(\wlb_b[1] ),
    .A(\wl[1] ),
    .VSS(VGND));
 sg13cmos5l_inv_1 u_wlb2a (.VDD(VPWR),
    .Y(\wlb_a[2] ),
    .A(\wl[2] ),
    .VSS(VGND));
 sg13cmos5l_inv_1 u_wlb2b (.VDD(VPWR),
    .Y(\wlb_b[2] ),
    .A(\wl[2] ),
    .VSS(VGND));
endmodule
