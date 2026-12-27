module tlablab_ufpga_group (clk,
    clr,
    group_n,
    rst_n,
    VPWR,
    VGND,
    d,
    ex,
    out,
    q,
    q_below,
    ui,
    word_n);
 input clk;
 input clr;
 input group_n;
 input rst_n;
 inout VPWR;
 inout VGND;
 input [7:0] d;
 input [9:0] ex;
 output [3:0] out;
 output [3:0] q;
 input [3:0] q_below;
 input [7:0] ui;
 input [14:0] word_n;

 wire clr_b;
 wire \g_cfg[0].u_bit.q ;
 wire \g_cfg[0].u_bit.qn ;
 wire \g_cfg[0].u_bit.wl ;
 wire \g_cfg[10].u_bit.q ;
 wire \g_cfg[10].u_bit.qn ;
 wire \g_cfg[10].u_bit.wl ;
 wire \g_cfg[11].u_bit.q ;
 wire \g_cfg[11].u_bit.qn ;
 wire \g_cfg[12].u_bit.q ;
 wire \g_cfg[12].u_bit.qn ;
 wire \g_cfg[13].u_bit.q ;
 wire \g_cfg[13].u_bit.qn ;
 wire \g_cfg[14].u_bit.q ;
 wire \g_cfg[14].u_bit.qn ;
 wire \g_cfg[15].u_bit.q ;
 wire \g_cfg[15].u_bit.qn ;
 wire \g_cfg[16].u_bit.q ;
 wire \g_cfg[16].u_bit.qn ;
 wire \g_cfg[16].u_bit.wl ;
 wire \g_cfg[17].u_bit.q ;
 wire \g_cfg[17].u_bit.qn ;
 wire \g_cfg[18].u_bit.q ;
 wire \g_cfg[18].u_bit.qn ;
 wire \g_cfg[19].u_bit.q ;
 wire \g_cfg[19].u_bit.qn ;
 wire \g_cfg[1].u_bit.q ;
 wire \g_cfg[1].u_bit.qn ;
 wire \g_cfg[20].u_bit.q ;
 wire \g_cfg[20].u_bit.qn ;
 wire \g_cfg[21].u_bit.q ;
 wire \g_cfg[21].u_bit.qn ;
 wire \g_cfg[22].u_bit.q ;
 wire \g_cfg[22].u_bit.qn ;
 wire \g_cfg[23].u_bit.q ;
 wire \g_cfg[23].u_bit.qn ;
 wire \g_cfg[2].u_bit.q ;
 wire \g_cfg[2].u_bit.qn ;
 wire \g_cfg[3].u_bit.q ;
 wire \g_cfg[3].u_bit.qn ;
 wire \g_cfg[4].u_bit.q ;
 wire \g_cfg[4].u_bit.qn ;
 wire \g_cfg[5].u_bit.q ;
 wire \g_cfg[5].u_bit.qn ;
 wire \g_cfg[6].u_bit.q ;
 wire \g_cfg[6].u_bit.qn ;
 wire \g_cfg[7].u_bit.q ;
 wire \g_cfg[7].u_bit.qn ;
 wire \g_cfg[8].u_bit.q ;
 wire \g_cfg[8].u_bit.qn ;
 wire \g_cfg[9].u_bit.q ;
 wire \g_cfg[9].u_bit.qn ;
 wire \g_clb[0].src[0] ;
 wire \g_clb[0].src[10] ;
 wire \g_clb[0].src[11] ;
 wire \g_clb[0].src[14] ;
 wire \g_clb[0].src[2] ;
 wire \g_clb[0].u_clb.clr_b ;
 wire \g_clb[0].u_clb.g_cfg[0].u_hi.q ;
 wire \g_clb[0].u_clb.g_cfg[0].u_hi.qn ;
 wire \g_clb[0].u_clb.g_cfg[0].u_hi.wl ;
 wire \g_clb[0].u_clb.g_cfg[0].u_isel.q ;
 wire \g_clb[0].u_clb.g_cfg[0].u_isel.qn ;
 wire \g_clb[0].u_clb.g_cfg[0].u_isel.wl ;
 wire \g_clb[0].u_clb.g_cfg[0].u_lo.q ;
 wire \g_clb[0].u_clb.g_cfg[0].u_lo.qn ;
 wire \g_clb[0].u_clb.g_cfg[0].u_lo.wl ;
 wire \g_clb[0].u_clb.g_cfg[1].u_hi.q ;
 wire \g_clb[0].u_clb.g_cfg[1].u_hi.qn ;
 wire \g_clb[0].u_clb.g_cfg[1].u_isel.q ;
 wire \g_clb[0].u_clb.g_cfg[1].u_isel.qn ;
 wire \g_clb[0].u_clb.g_cfg[1].u_lo.q ;
 wire \g_clb[0].u_clb.g_cfg[1].u_lo.qn ;
 wire \g_clb[0].u_clb.g_cfg[2].u_hi.q ;
 wire \g_clb[0].u_clb.g_cfg[2].u_hi.qn ;
 wire \g_clb[0].u_clb.g_cfg[2].u_isel.q ;
 wire \g_clb[0].u_clb.g_cfg[2].u_isel.qn ;
 wire \g_clb[0].u_clb.g_cfg[2].u_lo.q ;
 wire \g_clb[0].u_clb.g_cfg[2].u_lo.qn ;
 wire \g_clb[0].u_clb.g_cfg[3].u_hi.q ;
 wire \g_clb[0].u_clb.g_cfg[3].u_hi.qn ;
 wire \g_clb[0].u_clb.g_cfg[3].u_isel.q ;
 wire \g_clb[0].u_clb.g_cfg[3].u_isel.qn ;
 wire \g_clb[0].u_clb.g_cfg[3].u_lo.q ;
 wire \g_clb[0].u_clb.g_cfg[3].u_lo.qn ;
 wire \g_clb[0].u_clb.g_cfg[4].u_hi.q ;
 wire \g_clb[0].u_clb.g_cfg[4].u_hi.qn ;
 wire \g_clb[0].u_clb.g_cfg[4].u_isel.q ;
 wire \g_clb[0].u_clb.g_cfg[4].u_isel.qn ;
 wire \g_clb[0].u_clb.g_cfg[4].u_lo.q ;
 wire \g_clb[0].u_clb.g_cfg[4].u_lo.qn ;
 wire \g_clb[0].u_clb.g_cfg[5].u_hi.q ;
 wire \g_clb[0].u_clb.g_cfg[5].u_hi.qn ;
 wire \g_clb[0].u_clb.g_cfg[5].u_isel.q ;
 wire \g_clb[0].u_clb.g_cfg[5].u_isel.qn ;
 wire \g_clb[0].u_clb.g_cfg[5].u_lo.q ;
 wire \g_clb[0].u_clb.g_cfg[5].u_lo.qn ;
 wire \g_clb[0].u_clb.g_cfg[6].u_hi.q ;
 wire \g_clb[0].u_clb.g_cfg[6].u_hi.qn ;
 wire \g_clb[0].u_clb.g_cfg[6].u_isel.q ;
 wire \g_clb[0].u_clb.g_cfg[6].u_isel.qn ;
 wire \g_clb[0].u_clb.g_cfg[6].u_lo.q ;
 wire \g_clb[0].u_clb.g_cfg[6].u_lo.qn ;
 wire \g_clb[0].u_clb.g_cfg[7].u_hi.q ;
 wire \g_clb[0].u_clb.g_cfg[7].u_hi.qn ;
 wire \g_clb[0].u_clb.g_cfg[7].u_isel.q ;
 wire \g_clb[0].u_clb.g_cfg[7].u_isel.qn ;
 wire \g_clb[0].u_clb.g_cfg[7].u_lo.q ;
 wire \g_clb[0].u_clb.g_cfg[7].u_lo.qn ;
 wire \g_clb[0].u_clb.g_in[0].u_imux.y ;
 wire \g_clb[0].u_clb.g_in[1].u_imux.y ;
 wire \g_clb[0].u_clb.g_in[2].u_imux.y ;
 wire \g_clb[0].u_clb.g_in[3].u_imux.y ;
 wire \g_clb[0].u_clb.lut_out ;
 wire \g_clb[0].u_clb.out ;
 wire \g_clb[0].u_clb.u_lut.m[0] ;
 wire \g_clb[0].u_clb.u_lut.m[1] ;
 wire \g_clb[0].u_clb.u_lut.m[2] ;
 wire \g_clb[0].u_clb.u_lut.m[3] ;
 wire \g_clb[1].u_clb.clr_b ;
 wire \g_clb[1].u_clb.g_cfg[0].u_hi.q ;
 wire \g_clb[1].u_clb.g_cfg[0].u_hi.qn ;
 wire \g_clb[1].u_clb.g_cfg[0].u_hi.wl ;
 wire \g_clb[1].u_clb.g_cfg[0].u_isel.q ;
 wire \g_clb[1].u_clb.g_cfg[0].u_isel.qn ;
 wire \g_clb[1].u_clb.g_cfg[0].u_isel.wl ;
 wire \g_clb[1].u_clb.g_cfg[0].u_lo.q ;
 wire \g_clb[1].u_clb.g_cfg[0].u_lo.qn ;
 wire \g_clb[1].u_clb.g_cfg[0].u_lo.wl ;
 wire \g_clb[1].u_clb.g_cfg[1].u_hi.q ;
 wire \g_clb[1].u_clb.g_cfg[1].u_hi.qn ;
 wire \g_clb[1].u_clb.g_cfg[1].u_isel.q ;
 wire \g_clb[1].u_clb.g_cfg[1].u_isel.qn ;
 wire \g_clb[1].u_clb.g_cfg[1].u_lo.q ;
 wire \g_clb[1].u_clb.g_cfg[1].u_lo.qn ;
 wire \g_clb[1].u_clb.g_cfg[2].u_hi.q ;
 wire \g_clb[1].u_clb.g_cfg[2].u_hi.qn ;
 wire \g_clb[1].u_clb.g_cfg[2].u_isel.q ;
 wire \g_clb[1].u_clb.g_cfg[2].u_isel.qn ;
 wire \g_clb[1].u_clb.g_cfg[2].u_lo.q ;
 wire \g_clb[1].u_clb.g_cfg[2].u_lo.qn ;
 wire \g_clb[1].u_clb.g_cfg[3].u_hi.q ;
 wire \g_clb[1].u_clb.g_cfg[3].u_hi.qn ;
 wire \g_clb[1].u_clb.g_cfg[3].u_isel.q ;
 wire \g_clb[1].u_clb.g_cfg[3].u_isel.qn ;
 wire \g_clb[1].u_clb.g_cfg[3].u_lo.q ;
 wire \g_clb[1].u_clb.g_cfg[3].u_lo.qn ;
 wire \g_clb[1].u_clb.g_cfg[4].u_hi.q ;
 wire \g_clb[1].u_clb.g_cfg[4].u_hi.qn ;
 wire \g_clb[1].u_clb.g_cfg[4].u_isel.q ;
 wire \g_clb[1].u_clb.g_cfg[4].u_isel.qn ;
 wire \g_clb[1].u_clb.g_cfg[4].u_lo.q ;
 wire \g_clb[1].u_clb.g_cfg[4].u_lo.qn ;
 wire \g_clb[1].u_clb.g_cfg[5].u_hi.q ;
 wire \g_clb[1].u_clb.g_cfg[5].u_hi.qn ;
 wire \g_clb[1].u_clb.g_cfg[5].u_isel.q ;
 wire \g_clb[1].u_clb.g_cfg[5].u_isel.qn ;
 wire \g_clb[1].u_clb.g_cfg[5].u_lo.q ;
 wire \g_clb[1].u_clb.g_cfg[5].u_lo.qn ;
 wire \g_clb[1].u_clb.g_cfg[6].u_hi.q ;
 wire \g_clb[1].u_clb.g_cfg[6].u_hi.qn ;
 wire \g_clb[1].u_clb.g_cfg[6].u_isel.q ;
 wire \g_clb[1].u_clb.g_cfg[6].u_isel.qn ;
 wire \g_clb[1].u_clb.g_cfg[6].u_lo.q ;
 wire \g_clb[1].u_clb.g_cfg[6].u_lo.qn ;
 wire \g_clb[1].u_clb.g_cfg[7].u_hi.q ;
 wire \g_clb[1].u_clb.g_cfg[7].u_hi.qn ;
 wire \g_clb[1].u_clb.g_cfg[7].u_isel.q ;
 wire \g_clb[1].u_clb.g_cfg[7].u_isel.qn ;
 wire \g_clb[1].u_clb.g_cfg[7].u_lo.q ;
 wire \g_clb[1].u_clb.g_cfg[7].u_lo.qn ;
 wire \g_clb[1].u_clb.g_in[0].u_imux.y ;
 wire \g_clb[1].u_clb.g_in[1].u_imux.y ;
 wire \g_clb[1].u_clb.g_in[2].u_imux.y ;
 wire \g_clb[1].u_clb.g_in[3].u_imux.y ;
 wire \g_clb[1].u_clb.lut_out ;
 wire \g_clb[1].u_clb.out ;
 wire \g_clb[1].u_clb.q ;
 wire \g_clb[1].u_clb.u_lut.m[0] ;
 wire \g_clb[1].u_clb.u_lut.m[1] ;
 wire \g_clb[1].u_clb.u_lut.m[2] ;
 wire \g_clb[1].u_clb.u_lut.m[3] ;
 wire \g_clb[2].u_clb.clr_b ;
 wire \g_clb[2].u_clb.g_cfg[0].u_hi.q ;
 wire \g_clb[2].u_clb.g_cfg[0].u_hi.qn ;
 wire \g_clb[2].u_clb.g_cfg[0].u_hi.wl ;
 wire \g_clb[2].u_clb.g_cfg[0].u_isel.q ;
 wire \g_clb[2].u_clb.g_cfg[0].u_isel.qn ;
 wire \g_clb[2].u_clb.g_cfg[0].u_isel.wl ;
 wire \g_clb[2].u_clb.g_cfg[0].u_lo.q ;
 wire \g_clb[2].u_clb.g_cfg[0].u_lo.qn ;
 wire \g_clb[2].u_clb.g_cfg[0].u_lo.wl ;
 wire \g_clb[2].u_clb.g_cfg[1].u_hi.q ;
 wire \g_clb[2].u_clb.g_cfg[1].u_hi.qn ;
 wire \g_clb[2].u_clb.g_cfg[1].u_isel.q ;
 wire \g_clb[2].u_clb.g_cfg[1].u_isel.qn ;
 wire \g_clb[2].u_clb.g_cfg[1].u_lo.q ;
 wire \g_clb[2].u_clb.g_cfg[1].u_lo.qn ;
 wire \g_clb[2].u_clb.g_cfg[2].u_hi.q ;
 wire \g_clb[2].u_clb.g_cfg[2].u_hi.qn ;
 wire \g_clb[2].u_clb.g_cfg[2].u_isel.q ;
 wire \g_clb[2].u_clb.g_cfg[2].u_isel.qn ;
 wire \g_clb[2].u_clb.g_cfg[2].u_lo.q ;
 wire \g_clb[2].u_clb.g_cfg[2].u_lo.qn ;
 wire \g_clb[2].u_clb.g_cfg[3].u_hi.q ;
 wire \g_clb[2].u_clb.g_cfg[3].u_hi.qn ;
 wire \g_clb[2].u_clb.g_cfg[3].u_isel.q ;
 wire \g_clb[2].u_clb.g_cfg[3].u_isel.qn ;
 wire \g_clb[2].u_clb.g_cfg[3].u_lo.q ;
 wire \g_clb[2].u_clb.g_cfg[3].u_lo.qn ;
 wire \g_clb[2].u_clb.g_cfg[4].u_hi.q ;
 wire \g_clb[2].u_clb.g_cfg[4].u_hi.qn ;
 wire \g_clb[2].u_clb.g_cfg[4].u_isel.q ;
 wire \g_clb[2].u_clb.g_cfg[4].u_isel.qn ;
 wire \g_clb[2].u_clb.g_cfg[4].u_lo.q ;
 wire \g_clb[2].u_clb.g_cfg[4].u_lo.qn ;
 wire \g_clb[2].u_clb.g_cfg[5].u_hi.q ;
 wire \g_clb[2].u_clb.g_cfg[5].u_hi.qn ;
 wire \g_clb[2].u_clb.g_cfg[5].u_isel.q ;
 wire \g_clb[2].u_clb.g_cfg[5].u_isel.qn ;
 wire \g_clb[2].u_clb.g_cfg[5].u_lo.q ;
 wire \g_clb[2].u_clb.g_cfg[5].u_lo.qn ;
 wire \g_clb[2].u_clb.g_cfg[6].u_hi.q ;
 wire \g_clb[2].u_clb.g_cfg[6].u_hi.qn ;
 wire \g_clb[2].u_clb.g_cfg[6].u_isel.q ;
 wire \g_clb[2].u_clb.g_cfg[6].u_isel.qn ;
 wire \g_clb[2].u_clb.g_cfg[6].u_lo.q ;
 wire \g_clb[2].u_clb.g_cfg[6].u_lo.qn ;
 wire \g_clb[2].u_clb.g_cfg[7].u_hi.q ;
 wire \g_clb[2].u_clb.g_cfg[7].u_hi.qn ;
 wire \g_clb[2].u_clb.g_cfg[7].u_isel.q ;
 wire \g_clb[2].u_clb.g_cfg[7].u_isel.qn ;
 wire \g_clb[2].u_clb.g_cfg[7].u_lo.q ;
 wire \g_clb[2].u_clb.g_cfg[7].u_lo.qn ;
 wire \g_clb[2].u_clb.g_in[0].u_imux.y ;
 wire \g_clb[2].u_clb.g_in[1].u_imux.y ;
 wire \g_clb[2].u_clb.g_in[2].u_imux.y ;
 wire \g_clb[2].u_clb.g_in[3].u_imux.y ;
 wire \g_clb[2].u_clb.lut_out ;
 wire \g_clb[2].u_clb.out ;
 wire \g_clb[2].u_clb.q ;
 wire \g_clb[2].u_clb.u_lut.m[0] ;
 wire \g_clb[2].u_clb.u_lut.m[1] ;
 wire \g_clb[2].u_clb.u_lut.m[2] ;
 wire \g_clb[2].u_clb.u_lut.m[3] ;
 wire \g_clb[3].u_clb.clr_b ;
 wire \g_clb[3].u_clb.g_cfg[0].u_hi.q ;
 wire \g_clb[3].u_clb.g_cfg[0].u_hi.qn ;
 wire \g_clb[3].u_clb.g_cfg[0].u_hi.wl ;
 wire \g_clb[3].u_clb.g_cfg[0].u_isel.q ;
 wire \g_clb[3].u_clb.g_cfg[0].u_isel.qn ;
 wire \g_clb[3].u_clb.g_cfg[0].u_isel.wl ;
 wire \g_clb[3].u_clb.g_cfg[0].u_lo.q ;
 wire \g_clb[3].u_clb.g_cfg[0].u_lo.qn ;
 wire \g_clb[3].u_clb.g_cfg[0].u_lo.wl ;
 wire \g_clb[3].u_clb.g_cfg[1].u_hi.q ;
 wire \g_clb[3].u_clb.g_cfg[1].u_hi.qn ;
 wire \g_clb[3].u_clb.g_cfg[1].u_isel.q ;
 wire \g_clb[3].u_clb.g_cfg[1].u_isel.qn ;
 wire \g_clb[3].u_clb.g_cfg[1].u_lo.q ;
 wire \g_clb[3].u_clb.g_cfg[1].u_lo.qn ;
 wire \g_clb[3].u_clb.g_cfg[2].u_hi.q ;
 wire \g_clb[3].u_clb.g_cfg[2].u_hi.qn ;
 wire \g_clb[3].u_clb.g_cfg[2].u_isel.q ;
 wire \g_clb[3].u_clb.g_cfg[2].u_isel.qn ;
 wire \g_clb[3].u_clb.g_cfg[2].u_lo.q ;
 wire \g_clb[3].u_clb.g_cfg[2].u_lo.qn ;
 wire \g_clb[3].u_clb.g_cfg[3].u_hi.q ;
 wire \g_clb[3].u_clb.g_cfg[3].u_hi.qn ;
 wire \g_clb[3].u_clb.g_cfg[3].u_isel.q ;
 wire \g_clb[3].u_clb.g_cfg[3].u_isel.qn ;
 wire \g_clb[3].u_clb.g_cfg[3].u_lo.q ;
 wire \g_clb[3].u_clb.g_cfg[3].u_lo.qn ;
 wire \g_clb[3].u_clb.g_cfg[4].u_hi.q ;
 wire \g_clb[3].u_clb.g_cfg[4].u_hi.qn ;
 wire \g_clb[3].u_clb.g_cfg[4].u_isel.q ;
 wire \g_clb[3].u_clb.g_cfg[4].u_isel.qn ;
 wire \g_clb[3].u_clb.g_cfg[4].u_lo.q ;
 wire \g_clb[3].u_clb.g_cfg[4].u_lo.qn ;
 wire \g_clb[3].u_clb.g_cfg[5].u_hi.q ;
 wire \g_clb[3].u_clb.g_cfg[5].u_hi.qn ;
 wire \g_clb[3].u_clb.g_cfg[5].u_isel.q ;
 wire \g_clb[3].u_clb.g_cfg[5].u_isel.qn ;
 wire \g_clb[3].u_clb.g_cfg[5].u_lo.q ;
 wire \g_clb[3].u_clb.g_cfg[5].u_lo.qn ;
 wire \g_clb[3].u_clb.g_cfg[6].u_hi.q ;
 wire \g_clb[3].u_clb.g_cfg[6].u_hi.qn ;
 wire \g_clb[3].u_clb.g_cfg[6].u_isel.q ;
 wire \g_clb[3].u_clb.g_cfg[6].u_isel.qn ;
 wire \g_clb[3].u_clb.g_cfg[6].u_lo.q ;
 wire \g_clb[3].u_clb.g_cfg[6].u_lo.qn ;
 wire \g_clb[3].u_clb.g_cfg[7].u_hi.q ;
 wire \g_clb[3].u_clb.g_cfg[7].u_hi.qn ;
 wire \g_clb[3].u_clb.g_cfg[7].u_isel.q ;
 wire \g_clb[3].u_clb.g_cfg[7].u_isel.qn ;
 wire \g_clb[3].u_clb.g_cfg[7].u_lo.q ;
 wire \g_clb[3].u_clb.g_cfg[7].u_lo.qn ;
 wire \g_clb[3].u_clb.g_in[0].u_imux.y ;
 wire \g_clb[3].u_clb.g_in[1].u_imux.y ;
 wire \g_clb[3].u_clb.g_in[2].u_imux.y ;
 wire \g_clb[3].u_clb.g_in[3].u_imux.y ;
 wire \g_clb[3].u_clb.lut_out ;
 wire \g_clb[3].u_clb.out ;
 wire \g_clb[3].u_clb.q ;
 wire \g_clb[3].u_clb.u_lut.m[0] ;
 wire \g_clb[3].u_clb.u_lut.m[1] ;
 wire \g_clb[3].u_clb.u_lut.m[2] ;
 wire \g_clb[3].u_clb.u_lut.m[3] ;
 wire \g_line[0].high ;
 wire \g_line[0].low ;
 wire \g_line[0].u_low.m[0] ;
 wire \g_line[0].u_low.m[1] ;
 wire \g_line[0].u_low.m[2] ;
 wire \g_line[0].u_low.m[3] ;
 wire \g_line[1].high ;
 wire \g_line[1].low ;
 wire \g_line[1].u_low.m[0] ;
 wire \g_line[1].u_low.m[1] ;
 wire \g_line[1].u_low.m[2] ;
 wire \g_line[1].u_low.m[3] ;
 wire \g_line[2].high ;
 wire \g_line[2].low ;
 wire \g_line[2].u_low.m[0] ;
 wire \g_line[2].u_low.m[1] ;
 wire \g_line[2].u_low.m[2] ;
 wire \g_line[2].u_low.m[3] ;
 wire \g_line[3].high ;
 wire \g_line[3].low ;
 wire \g_line[3].u_low.m[0] ;
 wire \g_line[3].u_low.m[1] ;
 wire \g_line[3].u_low.m[2] ;
 wire \g_line[3].u_low.m[3] ;

 sg13cmos5l_decap_8 FILLER_0_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_0_110 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_0_131 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_0_14 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_0_159 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_0_169 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_0_21 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_0_277 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_0_28 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_0_282 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_0_330 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_0_35 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_0_367 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_0_399 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_0_57 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_0_7 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_0_80 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_0_82 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_1_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_1_102 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_1_137 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_1_14 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_1_21 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_1_228 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_1_25 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_1_294 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_1_357 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_1_7 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_2_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_2_14 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_2_158 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_2_186 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_2_196 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_2_21 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_2_217 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_2_250 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_2_333 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_2_355 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_2_365 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_2_67 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_2_7 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_3_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_3_121 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_3_14 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_3_21 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_3_212 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_3_333 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_3_377 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_3_406 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_3_408 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_3_67 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_3_7 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_4_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_4_14 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_4_145 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_4_185 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_4_21 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_4_217 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_4_227 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_4_255 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_4_343 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_4_67 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_4_7 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_4_89 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_5_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_5_107 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_5_120 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_5_14 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_5_152 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_5_21 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_5_255 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_5_281 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_5_292 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_5_332 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_5_7 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_5_88 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_6_0 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_2 FILLER_6_128 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_6_14 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_6_156 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_6_207 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_4 FILLER_6_21 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_6_217 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_6_330 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_decap_8 FILLER_6_7 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_6_88 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_fill_1 FILLER_6_98 (.VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 _0_ (.A(\g_clb[0].u_clb.out ),
    .X(out[0]),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 _1_ (.A(\g_clb[1].u_clb.out ),
    .X(out[1]),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 _2_ (.A(\g_clb[2].u_clb.out ),
    .X(out[2]),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 _3_ (.A(\g_clb[3].u_clb.out ),
    .X(out[3]),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 _4_ (.A(\g_clb[0].src[0] ),
    .X(q[0]),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 _5_ (.A(\g_clb[1].u_clb.q ),
    .X(q[1]),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 _6_ (.A(\g_clb[2].u_clb.q ),
    .X(q[2]),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_1 _7_ (.A(\g_clb[3].u_clb.q ),
    .X(q[3]),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_nor2_1 \g_cfg[0].u_bit.u_clr  (.A(\g_cfg[0].u_bit.qn ),
    .B(clr_b),
    .Y(\g_cfg[0].u_bit.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_cfg[0].u_bit.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[0]),
    .A2(\g_cfg[0].u_bit.wl ),
    .Y(\g_cfg[0].u_bit.qn ),
    .B1(\g_cfg[0].u_bit.q ));
 sg13cmos5l_nor2_1 \g_cfg[10].u_bit.u_clr  (.A(\g_cfg[10].u_bit.qn ),
    .B(clr_b),
    .Y(\g_cfg[10].u_bit.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_cfg[10].u_bit.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[2]),
    .A2(\g_cfg[10].u_bit.wl ),
    .Y(\g_cfg[10].u_bit.qn ),
    .B1(\g_cfg[10].u_bit.q ));
 sg13cmos5l_nor2_1 \g_cfg[11].u_bit.u_clr  (.A(\g_cfg[11].u_bit.qn ),
    .B(clr_b),
    .Y(\g_cfg[11].u_bit.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_cfg[11].u_bit.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[3]),
    .A2(\g_cfg[10].u_bit.wl ),
    .Y(\g_cfg[11].u_bit.qn ),
    .B1(\g_cfg[11].u_bit.q ));
 sg13cmos5l_nor2_1 \g_cfg[12].u_bit.u_clr  (.A(\g_cfg[12].u_bit.qn ),
    .B(clr_b),
    .Y(\g_cfg[12].u_bit.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_cfg[12].u_bit.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[4]),
    .A2(\g_cfg[10].u_bit.wl ),
    .Y(\g_cfg[12].u_bit.qn ),
    .B1(\g_cfg[12].u_bit.q ));
 sg13cmos5l_nor2_1 \g_cfg[13].u_bit.u_clr  (.A(\g_cfg[13].u_bit.qn ),
    .B(clr_b),
    .Y(\g_cfg[13].u_bit.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_cfg[13].u_bit.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[5]),
    .A2(\g_cfg[10].u_bit.wl ),
    .Y(\g_cfg[13].u_bit.qn ),
    .B1(\g_cfg[13].u_bit.q ));
 sg13cmos5l_nor2_1 \g_cfg[14].u_bit.u_clr  (.A(\g_cfg[14].u_bit.qn ),
    .B(clr_b),
    .Y(\g_cfg[14].u_bit.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_cfg[14].u_bit.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[6]),
    .A2(\g_cfg[10].u_bit.wl ),
    .Y(\g_cfg[14].u_bit.qn ),
    .B1(\g_cfg[14].u_bit.q ));
 sg13cmos5l_nor2_1 \g_cfg[15].u_bit.u_clr  (.A(\g_cfg[15].u_bit.qn ),
    .B(clr_b),
    .Y(\g_cfg[15].u_bit.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_cfg[15].u_bit.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[7]),
    .A2(\g_cfg[10].u_bit.wl ),
    .Y(\g_cfg[15].u_bit.qn ),
    .B1(\g_cfg[15].u_bit.q ));
 sg13cmos5l_nor2_1 \g_cfg[16].u_bit.u_clr  (.A(\g_cfg[16].u_bit.qn ),
    .B(clr_b),
    .Y(\g_cfg[16].u_bit.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_cfg[16].u_bit.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[0]),
    .A2(\g_cfg[16].u_bit.wl ),
    .Y(\g_cfg[16].u_bit.qn ),
    .B1(\g_cfg[16].u_bit.q ));
 sg13cmos5l_nor2_1 \g_cfg[17].u_bit.u_clr  (.A(\g_cfg[17].u_bit.qn ),
    .B(clr_b),
    .Y(\g_cfg[17].u_bit.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_cfg[17].u_bit.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[1]),
    .A2(\g_cfg[16].u_bit.wl ),
    .Y(\g_cfg[17].u_bit.qn ),
    .B1(\g_cfg[17].u_bit.q ));
 sg13cmos5l_nor2_1 \g_cfg[18].u_bit.u_clr  (.A(\g_cfg[18].u_bit.qn ),
    .B(clr_b),
    .Y(\g_cfg[18].u_bit.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_cfg[18].u_bit.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[2]),
    .A2(\g_cfg[16].u_bit.wl ),
    .Y(\g_cfg[18].u_bit.qn ),
    .B1(\g_cfg[18].u_bit.q ));
 sg13cmos5l_nor2_1 \g_cfg[19].u_bit.u_clr  (.A(\g_cfg[19].u_bit.qn ),
    .B(clr_b),
    .Y(\g_cfg[19].u_bit.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_cfg[19].u_bit.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[3]),
    .A2(\g_cfg[16].u_bit.wl ),
    .Y(\g_cfg[19].u_bit.qn ),
    .B1(\g_cfg[19].u_bit.q ));
 sg13cmos5l_nor2_1 \g_cfg[1].u_bit.u_clr  (.A(\g_cfg[1].u_bit.qn ),
    .B(clr_b),
    .Y(\g_cfg[1].u_bit.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_cfg[1].u_bit.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[1]),
    .A2(\g_cfg[0].u_bit.wl ),
    .Y(\g_cfg[1].u_bit.qn ),
    .B1(\g_cfg[1].u_bit.q ));
 sg13cmos5l_nor2_1 \g_cfg[20].u_bit.u_clr  (.A(\g_cfg[20].u_bit.qn ),
    .B(clr_b),
    .Y(\g_cfg[20].u_bit.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_cfg[20].u_bit.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[4]),
    .A2(\g_cfg[16].u_bit.wl ),
    .Y(\g_cfg[20].u_bit.qn ),
    .B1(\g_cfg[20].u_bit.q ));
 sg13cmos5l_nor2_1 \g_cfg[21].u_bit.u_clr  (.A(\g_cfg[21].u_bit.qn ),
    .B(clr_b),
    .Y(\g_cfg[21].u_bit.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_cfg[21].u_bit.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[5]),
    .A2(\g_cfg[16].u_bit.wl ),
    .Y(\g_cfg[21].u_bit.qn ),
    .B1(\g_cfg[21].u_bit.q ));
 sg13cmos5l_nor2_1 \g_cfg[22].u_bit.u_clr  (.A(\g_cfg[22].u_bit.qn ),
    .B(clr_b),
    .Y(\g_cfg[22].u_bit.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_cfg[22].u_bit.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[6]),
    .A2(\g_cfg[16].u_bit.wl ),
    .Y(\g_cfg[22].u_bit.qn ),
    .B1(\g_cfg[22].u_bit.q ));
 sg13cmos5l_nor2_1 \g_cfg[23].u_bit.u_clr  (.A(\g_cfg[23].u_bit.qn ),
    .B(clr_b),
    .Y(\g_cfg[23].u_bit.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_cfg[23].u_bit.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[7]),
    .A2(\g_cfg[16].u_bit.wl ),
    .Y(\g_cfg[23].u_bit.qn ),
    .B1(\g_cfg[23].u_bit.q ));
 sg13cmos5l_nor2_1 \g_cfg[2].u_bit.u_clr  (.A(\g_cfg[2].u_bit.qn ),
    .B(clr_b),
    .Y(\g_cfg[2].u_bit.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_cfg[2].u_bit.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[2]),
    .A2(\g_cfg[0].u_bit.wl ),
    .Y(\g_cfg[2].u_bit.qn ),
    .B1(\g_cfg[2].u_bit.q ));
 sg13cmos5l_nor2_1 \g_cfg[3].u_bit.u_clr  (.A(\g_cfg[3].u_bit.qn ),
    .B(clr_b),
    .Y(\g_cfg[3].u_bit.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_cfg[3].u_bit.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[3]),
    .A2(\g_cfg[0].u_bit.wl ),
    .Y(\g_cfg[3].u_bit.qn ),
    .B1(\g_cfg[3].u_bit.q ));
 sg13cmos5l_nor2_1 \g_cfg[4].u_bit.u_clr  (.A(\g_cfg[4].u_bit.qn ),
    .B(clr_b),
    .Y(\g_cfg[4].u_bit.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_cfg[4].u_bit.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[4]),
    .A2(\g_cfg[0].u_bit.wl ),
    .Y(\g_cfg[4].u_bit.qn ),
    .B1(\g_cfg[4].u_bit.q ));
 sg13cmos5l_nor2_1 \g_cfg[5].u_bit.u_clr  (.A(\g_cfg[5].u_bit.qn ),
    .B(clr_b),
    .Y(\g_cfg[5].u_bit.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_cfg[5].u_bit.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[5]),
    .A2(\g_cfg[0].u_bit.wl ),
    .Y(\g_cfg[5].u_bit.qn ),
    .B1(\g_cfg[5].u_bit.q ));
 sg13cmos5l_nor2_1 \g_cfg[6].u_bit.u_clr  (.A(\g_cfg[6].u_bit.qn ),
    .B(clr_b),
    .Y(\g_cfg[6].u_bit.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_cfg[6].u_bit.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[6]),
    .A2(\g_cfg[0].u_bit.wl ),
    .Y(\g_cfg[6].u_bit.qn ),
    .B1(\g_cfg[6].u_bit.q ));
 sg13cmos5l_nor2_1 \g_cfg[7].u_bit.u_clr  (.A(\g_cfg[7].u_bit.qn ),
    .B(clr_b),
    .Y(\g_cfg[7].u_bit.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_cfg[7].u_bit.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[7]),
    .A2(\g_cfg[0].u_bit.wl ),
    .Y(\g_cfg[7].u_bit.qn ),
    .B1(\g_cfg[7].u_bit.q ));
 sg13cmos5l_nor2_1 \g_cfg[8].u_bit.u_clr  (.A(\g_cfg[8].u_bit.qn ),
    .B(clr_b),
    .Y(\g_cfg[8].u_bit.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_cfg[8].u_bit.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[0]),
    .A2(\g_cfg[10].u_bit.wl ),
    .Y(\g_cfg[8].u_bit.qn ),
    .B1(\g_cfg[8].u_bit.q ));
 sg13cmos5l_nor2_1 \g_cfg[9].u_bit.u_clr  (.A(\g_cfg[9].u_bit.qn ),
    .B(clr_b),
    .Y(\g_cfg[9].u_bit.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_cfg[9].u_bit.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[1]),
    .A2(\g_cfg[10].u_bit.wl ),
    .Y(\g_cfg[9].u_bit.qn ),
    .B1(\g_cfg[9].u_bit.q ));
 sg13cmos5l_nor2_1 \g_clb[0].u_clb.g_cfg[0].u_hi.u_clr  (.A(\g_clb[0].u_clb.g_cfg[0].u_hi.qn ),
    .B(\g_clb[0].u_clb.clr_b ),
    .Y(\g_clb[0].u_clb.g_cfg[0].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[0].u_clb.g_cfg[0].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[0]),
    .A2(\g_clb[0].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[0].u_clb.g_cfg[0].u_hi.qn ),
    .B1(\g_clb[0].u_clb.g_cfg[0].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[0].u_clb.g_cfg[0].u_isel.u_clr  (.A(\g_clb[0].u_clb.g_cfg[0].u_isel.qn ),
    .B(\g_clb[0].u_clb.clr_b ),
    .Y(\g_clb[0].u_clb.g_cfg[0].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[0].u_clb.g_cfg[0].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[0]),
    .A2(\g_clb[0].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[0].u_clb.g_cfg[0].u_isel.qn ),
    .B1(\g_clb[0].u_clb.g_cfg[0].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[0].u_clb.g_cfg[0].u_lo.u_clr  (.A(\g_clb[0].u_clb.g_cfg[0].u_lo.qn ),
    .B(\g_clb[0].u_clb.clr_b ),
    .Y(\g_clb[0].u_clb.g_cfg[0].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[0].u_clb.g_cfg[0].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[0]),
    .A2(\g_clb[0].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[0].u_clb.g_cfg[0].u_lo.qn ),
    .B1(\g_clb[0].u_clb.g_cfg[0].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[0].u_clb.g_cfg[1].u_hi.u_clr  (.A(\g_clb[0].u_clb.g_cfg[1].u_hi.qn ),
    .B(\g_clb[0].u_clb.clr_b ),
    .Y(\g_clb[0].u_clb.g_cfg[1].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[0].u_clb.g_cfg[1].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[1]),
    .A2(\g_clb[0].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[0].u_clb.g_cfg[1].u_hi.qn ),
    .B1(\g_clb[0].u_clb.g_cfg[1].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[0].u_clb.g_cfg[1].u_isel.u_clr  (.A(\g_clb[0].u_clb.g_cfg[1].u_isel.qn ),
    .B(\g_clb[0].u_clb.clr_b ),
    .Y(\g_clb[0].u_clb.g_cfg[1].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[0].u_clb.g_cfg[1].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[1]),
    .A2(\g_clb[0].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[0].u_clb.g_cfg[1].u_isel.qn ),
    .B1(\g_clb[0].u_clb.g_cfg[1].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[0].u_clb.g_cfg[1].u_lo.u_clr  (.A(\g_clb[0].u_clb.g_cfg[1].u_lo.qn ),
    .B(\g_clb[0].u_clb.clr_b ),
    .Y(\g_clb[0].u_clb.g_cfg[1].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[0].u_clb.g_cfg[1].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[1]),
    .A2(\g_clb[0].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[0].u_clb.g_cfg[1].u_lo.qn ),
    .B1(\g_clb[0].u_clb.g_cfg[1].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[0].u_clb.g_cfg[2].u_hi.u_clr  (.A(\g_clb[0].u_clb.g_cfg[2].u_hi.qn ),
    .B(\g_clb[0].u_clb.clr_b ),
    .Y(\g_clb[0].u_clb.g_cfg[2].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[0].u_clb.g_cfg[2].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[2]),
    .A2(\g_clb[0].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[0].u_clb.g_cfg[2].u_hi.qn ),
    .B1(\g_clb[0].u_clb.g_cfg[2].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[0].u_clb.g_cfg[2].u_isel.u_clr  (.A(\g_clb[0].u_clb.g_cfg[2].u_isel.qn ),
    .B(\g_clb[0].u_clb.clr_b ),
    .Y(\g_clb[0].u_clb.g_cfg[2].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[0].u_clb.g_cfg[2].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[2]),
    .A2(\g_clb[0].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[0].u_clb.g_cfg[2].u_isel.qn ),
    .B1(\g_clb[0].u_clb.g_cfg[2].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[0].u_clb.g_cfg[2].u_lo.u_clr  (.A(\g_clb[0].u_clb.g_cfg[2].u_lo.qn ),
    .B(\g_clb[0].u_clb.clr_b ),
    .Y(\g_clb[0].u_clb.g_cfg[2].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[0].u_clb.g_cfg[2].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[2]),
    .A2(\g_clb[0].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[0].u_clb.g_cfg[2].u_lo.qn ),
    .B1(\g_clb[0].u_clb.g_cfg[2].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[0].u_clb.g_cfg[3].u_hi.u_clr  (.A(\g_clb[0].u_clb.g_cfg[3].u_hi.qn ),
    .B(\g_clb[0].u_clb.clr_b ),
    .Y(\g_clb[0].u_clb.g_cfg[3].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[0].u_clb.g_cfg[3].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[3]),
    .A2(\g_clb[0].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[0].u_clb.g_cfg[3].u_hi.qn ),
    .B1(\g_clb[0].u_clb.g_cfg[3].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[0].u_clb.g_cfg[3].u_isel.u_clr  (.A(\g_clb[0].u_clb.g_cfg[3].u_isel.qn ),
    .B(\g_clb[0].u_clb.clr_b ),
    .Y(\g_clb[0].u_clb.g_cfg[3].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[0].u_clb.g_cfg[3].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[3]),
    .A2(\g_clb[0].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[0].u_clb.g_cfg[3].u_isel.qn ),
    .B1(\g_clb[0].u_clb.g_cfg[3].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[0].u_clb.g_cfg[3].u_lo.u_clr  (.A(\g_clb[0].u_clb.g_cfg[3].u_lo.qn ),
    .B(\g_clb[0].u_clb.clr_b ),
    .Y(\g_clb[0].u_clb.g_cfg[3].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[0].u_clb.g_cfg[3].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[3]),
    .A2(\g_clb[0].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[0].u_clb.g_cfg[3].u_lo.qn ),
    .B1(\g_clb[0].u_clb.g_cfg[3].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[0].u_clb.g_cfg[4].u_hi.u_clr  (.A(\g_clb[0].u_clb.g_cfg[4].u_hi.qn ),
    .B(\g_clb[0].u_clb.clr_b ),
    .Y(\g_clb[0].u_clb.g_cfg[4].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[0].u_clb.g_cfg[4].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[4]),
    .A2(\g_clb[0].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[0].u_clb.g_cfg[4].u_hi.qn ),
    .B1(\g_clb[0].u_clb.g_cfg[4].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[0].u_clb.g_cfg[4].u_isel.u_clr  (.A(\g_clb[0].u_clb.g_cfg[4].u_isel.qn ),
    .B(\g_clb[0].u_clb.clr_b ),
    .Y(\g_clb[0].u_clb.g_cfg[4].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[0].u_clb.g_cfg[4].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[4]),
    .A2(\g_clb[0].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[0].u_clb.g_cfg[4].u_isel.qn ),
    .B1(\g_clb[0].u_clb.g_cfg[4].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[0].u_clb.g_cfg[4].u_lo.u_clr  (.A(\g_clb[0].u_clb.g_cfg[4].u_lo.qn ),
    .B(\g_clb[0].u_clb.clr_b ),
    .Y(\g_clb[0].u_clb.g_cfg[4].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[0].u_clb.g_cfg[4].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[4]),
    .A2(\g_clb[0].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[0].u_clb.g_cfg[4].u_lo.qn ),
    .B1(\g_clb[0].u_clb.g_cfg[4].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[0].u_clb.g_cfg[5].u_hi.u_clr  (.A(\g_clb[0].u_clb.g_cfg[5].u_hi.qn ),
    .B(\g_clb[0].u_clb.clr_b ),
    .Y(\g_clb[0].u_clb.g_cfg[5].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[0].u_clb.g_cfg[5].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[5]),
    .A2(\g_clb[0].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[0].u_clb.g_cfg[5].u_hi.qn ),
    .B1(\g_clb[0].u_clb.g_cfg[5].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[0].u_clb.g_cfg[5].u_isel.u_clr  (.A(\g_clb[0].u_clb.g_cfg[5].u_isel.qn ),
    .B(\g_clb[0].u_clb.clr_b ),
    .Y(\g_clb[0].u_clb.g_cfg[5].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[0].u_clb.g_cfg[5].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[5]),
    .A2(\g_clb[0].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[0].u_clb.g_cfg[5].u_isel.qn ),
    .B1(\g_clb[0].u_clb.g_cfg[5].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[0].u_clb.g_cfg[5].u_lo.u_clr  (.A(\g_clb[0].u_clb.g_cfg[5].u_lo.qn ),
    .B(\g_clb[0].u_clb.clr_b ),
    .Y(\g_clb[0].u_clb.g_cfg[5].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[0].u_clb.g_cfg[5].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[5]),
    .A2(\g_clb[0].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[0].u_clb.g_cfg[5].u_lo.qn ),
    .B1(\g_clb[0].u_clb.g_cfg[5].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[0].u_clb.g_cfg[6].u_hi.u_clr  (.A(\g_clb[0].u_clb.g_cfg[6].u_hi.qn ),
    .B(\g_clb[0].u_clb.clr_b ),
    .Y(\g_clb[0].u_clb.g_cfg[6].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[0].u_clb.g_cfg[6].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[6]),
    .A2(\g_clb[0].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[0].u_clb.g_cfg[6].u_hi.qn ),
    .B1(\g_clb[0].u_clb.g_cfg[6].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[0].u_clb.g_cfg[6].u_isel.u_clr  (.A(\g_clb[0].u_clb.g_cfg[6].u_isel.qn ),
    .B(\g_clb[0].u_clb.clr_b ),
    .Y(\g_clb[0].u_clb.g_cfg[6].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[0].u_clb.g_cfg[6].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[6]),
    .A2(\g_clb[0].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[0].u_clb.g_cfg[6].u_isel.qn ),
    .B1(\g_clb[0].u_clb.g_cfg[6].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[0].u_clb.g_cfg[6].u_lo.u_clr  (.A(\g_clb[0].u_clb.g_cfg[6].u_lo.qn ),
    .B(\g_clb[0].u_clb.clr_b ),
    .Y(\g_clb[0].u_clb.g_cfg[6].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[0].u_clb.g_cfg[6].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[6]),
    .A2(\g_clb[0].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[0].u_clb.g_cfg[6].u_lo.qn ),
    .B1(\g_clb[0].u_clb.g_cfg[6].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[0].u_clb.g_cfg[7].u_hi.u_clr  (.A(\g_clb[0].u_clb.g_cfg[7].u_hi.qn ),
    .B(\g_clb[0].u_clb.clr_b ),
    .Y(\g_clb[0].u_clb.g_cfg[7].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[0].u_clb.g_cfg[7].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[7]),
    .A2(\g_clb[0].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[0].u_clb.g_cfg[7].u_hi.qn ),
    .B1(\g_clb[0].u_clb.g_cfg[7].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[0].u_clb.g_cfg[7].u_isel.u_clr  (.A(\g_clb[0].u_clb.g_cfg[7].u_isel.qn ),
    .B(\g_clb[0].u_clb.clr_b ),
    .Y(\g_clb[0].u_clb.g_cfg[7].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[0].u_clb.g_cfg[7].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[7]),
    .A2(\g_clb[0].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[0].u_clb.g_cfg[7].u_isel.qn ),
    .B1(\g_clb[0].u_clb.g_cfg[7].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[0].u_clb.g_cfg[7].u_lo.u_clr  (.A(\g_clb[0].u_clb.g_cfg[7].u_lo.qn ),
    .B(\g_clb[0].u_clb.clr_b ),
    .Y(\g_clb[0].u_clb.g_cfg[7].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[0].u_clb.g_cfg[7].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[7]),
    .A2(\g_clb[0].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[0].u_clb.g_cfg[7].u_lo.qn ),
    .B1(\g_clb[0].u_clb.g_cfg[7].u_lo.q ));
 sg13cmos5l_mux4_1 \g_clb[0].u_clb.g_in[0].u_imux.u_mux  (.S0(\g_clb[0].u_clb.g_cfg[0].u_isel.q ),
    .A0(\g_clb[0].src[0] ),
    .A1(q_below[3]),
    .A2(\g_clb[0].src[2] ),
    .A3(\g_clb[0].src[14] ),
    .S1(\g_clb[0].u_clb.g_cfg[1].u_isel.q ),
    .X(\g_clb[0].u_clb.g_in[0].u_imux.y ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[0].u_clb.g_in[1].u_imux.u_mux  (.S0(\g_clb[0].u_clb.g_cfg[2].u_isel.q ),
    .A0(q_below[3]),
    .A1(q_below[2]),
    .A2(\g_clb[0].src[11] ),
    .A3(\g_clb[0].src[2] ),
    .S1(\g_clb[0].u_clb.g_cfg[3].u_isel.q ),
    .X(\g_clb[0].u_clb.g_in[1].u_imux.y ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[0].u_clb.g_in[2].u_imux.u_mux  (.S0(\g_clb[0].u_clb.g_cfg[4].u_isel.q ),
    .A0(q_below[2]),
    .A1(q_below[1]),
    .A2(\g_clb[0].src[10] ),
    .A3(\g_clb[0].src[11] ),
    .S1(\g_clb[0].u_clb.g_cfg[5].u_isel.q ),
    .X(\g_clb[0].u_clb.g_in[2].u_imux.y ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[0].u_clb.g_in[3].u_imux.u_mux  (.S0(\g_clb[0].u_clb.g_cfg[6].u_isel.q ),
    .A0(q_below[1]),
    .A1(q_below[0]),
    .A2(\g_clb[0].src[14] ),
    .A3(\g_clb[0].src[10] ),
    .S1(\g_clb[0].u_clb.g_cfg[7].u_isel.q ),
    .X(\g_clb[0].u_clb.g_in[3].u_imux.y ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_2 \g_clb[0].u_clb.u_clr_b.genblk1.g_2.u_buf  (.A(clr),
    .X(\g_clb[0].u_clb.clr_b ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dfrbpq_1 \g_clb[0].u_clb.u_ff  (.RESET_B(rst_n),
    .VSS(VGND),
    .VDD(VPWR),
    .D(\g_clb[0].u_clb.lut_out ),
    .Q(\g_clb[0].src[0] ),
    .CLK(clk));
 sg13cmos5l_mux4_1 \g_clb[0].u_clb.u_lut.g_2.g_mux[0].u_mux  (.S0(\g_clb[0].u_clb.g_in[0].u_imux.y ),
    .A0(\g_clb[0].u_clb.g_cfg[0].u_lo.q ),
    .A1(\g_clb[0].u_clb.g_cfg[1].u_lo.q ),
    .A2(\g_clb[0].u_clb.g_cfg[2].u_lo.q ),
    .A3(\g_clb[0].u_clb.g_cfg[3].u_lo.q ),
    .S1(\g_clb[0].u_clb.g_in[1].u_imux.y ),
    .X(\g_clb[0].u_clb.u_lut.m[0] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[0].u_clb.u_lut.g_2.g_mux[1].u_mux  (.S0(\g_clb[0].u_clb.g_in[0].u_imux.y ),
    .A0(\g_clb[0].u_clb.g_cfg[4].u_lo.q ),
    .A1(\g_clb[0].u_clb.g_cfg[5].u_lo.q ),
    .A2(\g_clb[0].u_clb.g_cfg[6].u_lo.q ),
    .A3(\g_clb[0].u_clb.g_cfg[7].u_lo.q ),
    .S1(\g_clb[0].u_clb.g_in[1].u_imux.y ),
    .X(\g_clb[0].u_clb.u_lut.m[1] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[0].u_clb.u_lut.g_2.g_mux[2].u_mux  (.S0(\g_clb[0].u_clb.g_in[0].u_imux.y ),
    .A0(\g_clb[0].u_clb.g_cfg[0].u_hi.q ),
    .A1(\g_clb[0].u_clb.g_cfg[1].u_hi.q ),
    .A2(\g_clb[0].u_clb.g_cfg[2].u_hi.q ),
    .A3(\g_clb[0].u_clb.g_cfg[3].u_hi.q ),
    .S1(\g_clb[0].u_clb.g_in[1].u_imux.y ),
    .X(\g_clb[0].u_clb.u_lut.m[2] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[0].u_clb.u_lut.g_2.g_mux[3].u_mux  (.S0(\g_clb[0].u_clb.g_in[0].u_imux.y ),
    .A0(\g_clb[0].u_clb.g_cfg[4].u_hi.q ),
    .A1(\g_clb[0].u_clb.g_cfg[5].u_hi.q ),
    .A2(\g_clb[0].u_clb.g_cfg[6].u_hi.q ),
    .A3(\g_clb[0].u_clb.g_cfg[7].u_hi.q ),
    .S1(\g_clb[0].u_clb.g_in[1].u_imux.y ),
    .X(\g_clb[0].u_clb.u_lut.m[3] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[0].u_clb.u_lut.u_mux  (.S0(\g_clb[0].u_clb.g_in[2].u_imux.y ),
    .A0(\g_clb[0].u_clb.u_lut.m[0] ),
    .A1(\g_clb[0].u_clb.u_lut.m[1] ),
    .A2(\g_clb[0].u_clb.u_lut.m[2] ),
    .A3(\g_clb[0].u_clb.u_lut.m[3] ),
    .S1(\g_clb[0].u_clb.g_in[3].u_imux.y ),
    .X(\g_clb[0].u_clb.lut_out ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_1 \g_clb[0].u_clb.u_omux  (.A0(\g_clb[0].u_clb.lut_out ),
    .A1(\g_clb[0].src[0] ),
    .S(\g_cfg[5].u_bit.q ),
    .X(\g_clb[0].u_clb.out ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_nor2_1 \g_clb[1].u_clb.g_cfg[0].u_hi.u_clr  (.A(\g_clb[1].u_clb.g_cfg[0].u_hi.qn ),
    .B(\g_clb[1].u_clb.clr_b ),
    .Y(\g_clb[1].u_clb.g_cfg[0].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[1].u_clb.g_cfg[0].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[0]),
    .A2(\g_clb[1].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[1].u_clb.g_cfg[0].u_hi.qn ),
    .B1(\g_clb[1].u_clb.g_cfg[0].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[1].u_clb.g_cfg[0].u_isel.u_clr  (.A(\g_clb[1].u_clb.g_cfg[0].u_isel.qn ),
    .B(\g_clb[1].u_clb.clr_b ),
    .Y(\g_clb[1].u_clb.g_cfg[0].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[1].u_clb.g_cfg[0].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[0]),
    .A2(\g_clb[1].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[1].u_clb.g_cfg[0].u_isel.qn ),
    .B1(\g_clb[1].u_clb.g_cfg[0].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[1].u_clb.g_cfg[0].u_lo.u_clr  (.A(\g_clb[1].u_clb.g_cfg[0].u_lo.qn ),
    .B(\g_clb[1].u_clb.clr_b ),
    .Y(\g_clb[1].u_clb.g_cfg[0].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[1].u_clb.g_cfg[0].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[0]),
    .A2(\g_clb[1].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[1].u_clb.g_cfg[0].u_lo.qn ),
    .B1(\g_clb[1].u_clb.g_cfg[0].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[1].u_clb.g_cfg[1].u_hi.u_clr  (.A(\g_clb[1].u_clb.g_cfg[1].u_hi.qn ),
    .B(\g_clb[1].u_clb.clr_b ),
    .Y(\g_clb[1].u_clb.g_cfg[1].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[1].u_clb.g_cfg[1].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[1]),
    .A2(\g_clb[1].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[1].u_clb.g_cfg[1].u_hi.qn ),
    .B1(\g_clb[1].u_clb.g_cfg[1].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[1].u_clb.g_cfg[1].u_isel.u_clr  (.A(\g_clb[1].u_clb.g_cfg[1].u_isel.qn ),
    .B(\g_clb[1].u_clb.clr_b ),
    .Y(\g_clb[1].u_clb.g_cfg[1].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[1].u_clb.g_cfg[1].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[1]),
    .A2(\g_clb[1].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[1].u_clb.g_cfg[1].u_isel.qn ),
    .B1(\g_clb[1].u_clb.g_cfg[1].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[1].u_clb.g_cfg[1].u_lo.u_clr  (.A(\g_clb[1].u_clb.g_cfg[1].u_lo.qn ),
    .B(\g_clb[1].u_clb.clr_b ),
    .Y(\g_clb[1].u_clb.g_cfg[1].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[1].u_clb.g_cfg[1].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[1]),
    .A2(\g_clb[1].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[1].u_clb.g_cfg[1].u_lo.qn ),
    .B1(\g_clb[1].u_clb.g_cfg[1].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[1].u_clb.g_cfg[2].u_hi.u_clr  (.A(\g_clb[1].u_clb.g_cfg[2].u_hi.qn ),
    .B(\g_clb[1].u_clb.clr_b ),
    .Y(\g_clb[1].u_clb.g_cfg[2].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[1].u_clb.g_cfg[2].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[2]),
    .A2(\g_clb[1].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[1].u_clb.g_cfg[2].u_hi.qn ),
    .B1(\g_clb[1].u_clb.g_cfg[2].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[1].u_clb.g_cfg[2].u_isel.u_clr  (.A(\g_clb[1].u_clb.g_cfg[2].u_isel.qn ),
    .B(\g_clb[1].u_clb.clr_b ),
    .Y(\g_clb[1].u_clb.g_cfg[2].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[1].u_clb.g_cfg[2].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[2]),
    .A2(\g_clb[1].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[1].u_clb.g_cfg[2].u_isel.qn ),
    .B1(\g_clb[1].u_clb.g_cfg[2].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[1].u_clb.g_cfg[2].u_lo.u_clr  (.A(\g_clb[1].u_clb.g_cfg[2].u_lo.qn ),
    .B(\g_clb[1].u_clb.clr_b ),
    .Y(\g_clb[1].u_clb.g_cfg[2].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[1].u_clb.g_cfg[2].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[2]),
    .A2(\g_clb[1].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[1].u_clb.g_cfg[2].u_lo.qn ),
    .B1(\g_clb[1].u_clb.g_cfg[2].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[1].u_clb.g_cfg[3].u_hi.u_clr  (.A(\g_clb[1].u_clb.g_cfg[3].u_hi.qn ),
    .B(\g_clb[1].u_clb.clr_b ),
    .Y(\g_clb[1].u_clb.g_cfg[3].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[1].u_clb.g_cfg[3].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[3]),
    .A2(\g_clb[1].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[1].u_clb.g_cfg[3].u_hi.qn ),
    .B1(\g_clb[1].u_clb.g_cfg[3].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[1].u_clb.g_cfg[3].u_isel.u_clr  (.A(\g_clb[1].u_clb.g_cfg[3].u_isel.qn ),
    .B(\g_clb[1].u_clb.clr_b ),
    .Y(\g_clb[1].u_clb.g_cfg[3].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[1].u_clb.g_cfg[3].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[3]),
    .A2(\g_clb[1].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[1].u_clb.g_cfg[3].u_isel.qn ),
    .B1(\g_clb[1].u_clb.g_cfg[3].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[1].u_clb.g_cfg[3].u_lo.u_clr  (.A(\g_clb[1].u_clb.g_cfg[3].u_lo.qn ),
    .B(\g_clb[1].u_clb.clr_b ),
    .Y(\g_clb[1].u_clb.g_cfg[3].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[1].u_clb.g_cfg[3].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[3]),
    .A2(\g_clb[1].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[1].u_clb.g_cfg[3].u_lo.qn ),
    .B1(\g_clb[1].u_clb.g_cfg[3].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[1].u_clb.g_cfg[4].u_hi.u_clr  (.A(\g_clb[1].u_clb.g_cfg[4].u_hi.qn ),
    .B(\g_clb[1].u_clb.clr_b ),
    .Y(\g_clb[1].u_clb.g_cfg[4].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[1].u_clb.g_cfg[4].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[4]),
    .A2(\g_clb[1].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[1].u_clb.g_cfg[4].u_hi.qn ),
    .B1(\g_clb[1].u_clb.g_cfg[4].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[1].u_clb.g_cfg[4].u_isel.u_clr  (.A(\g_clb[1].u_clb.g_cfg[4].u_isel.qn ),
    .B(\g_clb[1].u_clb.clr_b ),
    .Y(\g_clb[1].u_clb.g_cfg[4].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[1].u_clb.g_cfg[4].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[4]),
    .A2(\g_clb[1].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[1].u_clb.g_cfg[4].u_isel.qn ),
    .B1(\g_clb[1].u_clb.g_cfg[4].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[1].u_clb.g_cfg[4].u_lo.u_clr  (.A(\g_clb[1].u_clb.g_cfg[4].u_lo.qn ),
    .B(\g_clb[1].u_clb.clr_b ),
    .Y(\g_clb[1].u_clb.g_cfg[4].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[1].u_clb.g_cfg[4].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[4]),
    .A2(\g_clb[1].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[1].u_clb.g_cfg[4].u_lo.qn ),
    .B1(\g_clb[1].u_clb.g_cfg[4].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[1].u_clb.g_cfg[5].u_hi.u_clr  (.A(\g_clb[1].u_clb.g_cfg[5].u_hi.qn ),
    .B(\g_clb[1].u_clb.clr_b ),
    .Y(\g_clb[1].u_clb.g_cfg[5].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[1].u_clb.g_cfg[5].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[5]),
    .A2(\g_clb[1].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[1].u_clb.g_cfg[5].u_hi.qn ),
    .B1(\g_clb[1].u_clb.g_cfg[5].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[1].u_clb.g_cfg[5].u_isel.u_clr  (.A(\g_clb[1].u_clb.g_cfg[5].u_isel.qn ),
    .B(\g_clb[1].u_clb.clr_b ),
    .Y(\g_clb[1].u_clb.g_cfg[5].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[1].u_clb.g_cfg[5].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[5]),
    .A2(\g_clb[1].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[1].u_clb.g_cfg[5].u_isel.qn ),
    .B1(\g_clb[1].u_clb.g_cfg[5].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[1].u_clb.g_cfg[5].u_lo.u_clr  (.A(\g_clb[1].u_clb.g_cfg[5].u_lo.qn ),
    .B(\g_clb[1].u_clb.clr_b ),
    .Y(\g_clb[1].u_clb.g_cfg[5].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[1].u_clb.g_cfg[5].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[5]),
    .A2(\g_clb[1].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[1].u_clb.g_cfg[5].u_lo.qn ),
    .B1(\g_clb[1].u_clb.g_cfg[5].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[1].u_clb.g_cfg[6].u_hi.u_clr  (.A(\g_clb[1].u_clb.g_cfg[6].u_hi.qn ),
    .B(\g_clb[1].u_clb.clr_b ),
    .Y(\g_clb[1].u_clb.g_cfg[6].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[1].u_clb.g_cfg[6].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[6]),
    .A2(\g_clb[1].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[1].u_clb.g_cfg[6].u_hi.qn ),
    .B1(\g_clb[1].u_clb.g_cfg[6].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[1].u_clb.g_cfg[6].u_isel.u_clr  (.A(\g_clb[1].u_clb.g_cfg[6].u_isel.qn ),
    .B(\g_clb[1].u_clb.clr_b ),
    .Y(\g_clb[1].u_clb.g_cfg[6].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[1].u_clb.g_cfg[6].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[6]),
    .A2(\g_clb[1].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[1].u_clb.g_cfg[6].u_isel.qn ),
    .B1(\g_clb[1].u_clb.g_cfg[6].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[1].u_clb.g_cfg[6].u_lo.u_clr  (.A(\g_clb[1].u_clb.g_cfg[6].u_lo.qn ),
    .B(\g_clb[1].u_clb.clr_b ),
    .Y(\g_clb[1].u_clb.g_cfg[6].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[1].u_clb.g_cfg[6].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[6]),
    .A2(\g_clb[1].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[1].u_clb.g_cfg[6].u_lo.qn ),
    .B1(\g_clb[1].u_clb.g_cfg[6].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[1].u_clb.g_cfg[7].u_hi.u_clr  (.A(\g_clb[1].u_clb.g_cfg[7].u_hi.qn ),
    .B(\g_clb[1].u_clb.clr_b ),
    .Y(\g_clb[1].u_clb.g_cfg[7].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[1].u_clb.g_cfg[7].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[7]),
    .A2(\g_clb[1].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[1].u_clb.g_cfg[7].u_hi.qn ),
    .B1(\g_clb[1].u_clb.g_cfg[7].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[1].u_clb.g_cfg[7].u_isel.u_clr  (.A(\g_clb[1].u_clb.g_cfg[7].u_isel.qn ),
    .B(\g_clb[1].u_clb.clr_b ),
    .Y(\g_clb[1].u_clb.g_cfg[7].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[1].u_clb.g_cfg[7].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[7]),
    .A2(\g_clb[1].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[1].u_clb.g_cfg[7].u_isel.qn ),
    .B1(\g_clb[1].u_clb.g_cfg[7].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[1].u_clb.g_cfg[7].u_lo.u_clr  (.A(\g_clb[1].u_clb.g_cfg[7].u_lo.qn ),
    .B(\g_clb[1].u_clb.clr_b ),
    .Y(\g_clb[1].u_clb.g_cfg[7].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[1].u_clb.g_cfg[7].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[7]),
    .A2(\g_clb[1].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[1].u_clb.g_cfg[7].u_lo.qn ),
    .B1(\g_clb[1].u_clb.g_cfg[7].u_lo.q ));
 sg13cmos5l_mux4_1 \g_clb[1].u_clb.g_in[0].u_imux.u_mux  (.S0(\g_clb[1].u_clb.g_cfg[0].u_isel.q ),
    .A0(\g_clb[1].u_clb.q ),
    .A1(\g_clb[0].u_clb.out ),
    .A2(\g_clb[0].src[2] ),
    .A3(\g_clb[0].src[14] ),
    .S1(\g_clb[1].u_clb.g_cfg[1].u_isel.q ),
    .X(\g_clb[1].u_clb.g_in[0].u_imux.y ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[1].u_clb.g_in[1].u_imux.u_mux  (.S0(\g_clb[1].u_clb.g_cfg[2].u_isel.q ),
    .A0(\g_clb[0].src[0] ),
    .A1(q_below[3]),
    .A2(\g_clb[0].src[11] ),
    .A3(\g_clb[0].src[2] ),
    .S1(\g_clb[1].u_clb.g_cfg[3].u_isel.q ),
    .X(\g_clb[1].u_clb.g_in[1].u_imux.y ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[1].u_clb.g_in[2].u_imux.u_mux  (.S0(\g_clb[1].u_clb.g_cfg[4].u_isel.q ),
    .A0(q_below[3]),
    .A1(q_below[2]),
    .A2(\g_clb[0].src[10] ),
    .A3(\g_clb[0].src[11] ),
    .S1(\g_clb[1].u_clb.g_cfg[5].u_isel.q ),
    .X(\g_clb[1].u_clb.g_in[2].u_imux.y ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[1].u_clb.g_in[3].u_imux.u_mux  (.S0(\g_clb[1].u_clb.g_cfg[6].u_isel.q ),
    .A0(q_below[2]),
    .A1(q_below[1]),
    .A2(\g_clb[0].src[14] ),
    .A3(\g_clb[0].src[10] ),
    .S1(\g_clb[1].u_clb.g_cfg[7].u_isel.q ),
    .X(\g_clb[1].u_clb.g_in[3].u_imux.y ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_2 \g_clb[1].u_clb.u_clr_b.genblk1.g_2.u_buf  (.A(clr),
    .X(\g_clb[1].u_clb.clr_b ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dfrbpq_1 \g_clb[1].u_clb.u_ff  (.RESET_B(rst_n),
    .VSS(VGND),
    .VDD(VPWR),
    .D(\g_clb[1].u_clb.lut_out ),
    .Q(\g_clb[1].u_clb.q ),
    .CLK(clk));
 sg13cmos5l_mux4_1 \g_clb[1].u_clb.u_lut.g_2.g_mux[0].u_mux  (.S0(\g_clb[1].u_clb.g_in[0].u_imux.y ),
    .A0(\g_clb[1].u_clb.g_cfg[0].u_lo.q ),
    .A1(\g_clb[1].u_clb.g_cfg[1].u_lo.q ),
    .A2(\g_clb[1].u_clb.g_cfg[2].u_lo.q ),
    .A3(\g_clb[1].u_clb.g_cfg[3].u_lo.q ),
    .S1(\g_clb[1].u_clb.g_in[1].u_imux.y ),
    .X(\g_clb[1].u_clb.u_lut.m[0] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[1].u_clb.u_lut.g_2.g_mux[1].u_mux  (.S0(\g_clb[1].u_clb.g_in[0].u_imux.y ),
    .A0(\g_clb[1].u_clb.g_cfg[4].u_lo.q ),
    .A1(\g_clb[1].u_clb.g_cfg[5].u_lo.q ),
    .A2(\g_clb[1].u_clb.g_cfg[6].u_lo.q ),
    .A3(\g_clb[1].u_clb.g_cfg[7].u_lo.q ),
    .S1(\g_clb[1].u_clb.g_in[1].u_imux.y ),
    .X(\g_clb[1].u_clb.u_lut.m[1] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[1].u_clb.u_lut.g_2.g_mux[2].u_mux  (.S0(\g_clb[1].u_clb.g_in[0].u_imux.y ),
    .A0(\g_clb[1].u_clb.g_cfg[0].u_hi.q ),
    .A1(\g_clb[1].u_clb.g_cfg[1].u_hi.q ),
    .A2(\g_clb[1].u_clb.g_cfg[2].u_hi.q ),
    .A3(\g_clb[1].u_clb.g_cfg[3].u_hi.q ),
    .S1(\g_clb[1].u_clb.g_in[1].u_imux.y ),
    .X(\g_clb[1].u_clb.u_lut.m[2] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[1].u_clb.u_lut.g_2.g_mux[3].u_mux  (.S0(\g_clb[1].u_clb.g_in[0].u_imux.y ),
    .A0(\g_clb[1].u_clb.g_cfg[4].u_hi.q ),
    .A1(\g_clb[1].u_clb.g_cfg[5].u_hi.q ),
    .A2(\g_clb[1].u_clb.g_cfg[6].u_hi.q ),
    .A3(\g_clb[1].u_clb.g_cfg[7].u_hi.q ),
    .S1(\g_clb[1].u_clb.g_in[1].u_imux.y ),
    .X(\g_clb[1].u_clb.u_lut.m[3] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[1].u_clb.u_lut.u_mux  (.S0(\g_clb[1].u_clb.g_in[2].u_imux.y ),
    .A0(\g_clb[1].u_clb.u_lut.m[0] ),
    .A1(\g_clb[1].u_clb.u_lut.m[1] ),
    .A2(\g_clb[1].u_clb.u_lut.m[2] ),
    .A3(\g_clb[1].u_clb.u_lut.m[3] ),
    .S1(\g_clb[1].u_clb.g_in[3].u_imux.y ),
    .X(\g_clb[1].u_clb.lut_out ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_1 \g_clb[1].u_clb.u_omux  (.A0(\g_clb[1].u_clb.lut_out ),
    .A1(\g_clb[1].u_clb.q ),
    .S(\g_cfg[11].u_bit.q ),
    .X(\g_clb[1].u_clb.out ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_nor2_1 \g_clb[2].u_clb.g_cfg[0].u_hi.u_clr  (.A(\g_clb[2].u_clb.g_cfg[0].u_hi.qn ),
    .B(\g_clb[2].u_clb.clr_b ),
    .Y(\g_clb[2].u_clb.g_cfg[0].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[2].u_clb.g_cfg[0].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[0]),
    .A2(\g_clb[2].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[2].u_clb.g_cfg[0].u_hi.qn ),
    .B1(\g_clb[2].u_clb.g_cfg[0].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[2].u_clb.g_cfg[0].u_isel.u_clr  (.A(\g_clb[2].u_clb.g_cfg[0].u_isel.qn ),
    .B(\g_clb[2].u_clb.clr_b ),
    .Y(\g_clb[2].u_clb.g_cfg[0].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[2].u_clb.g_cfg[0].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[0]),
    .A2(\g_clb[2].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[2].u_clb.g_cfg[0].u_isel.qn ),
    .B1(\g_clb[2].u_clb.g_cfg[0].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[2].u_clb.g_cfg[0].u_lo.u_clr  (.A(\g_clb[2].u_clb.g_cfg[0].u_lo.qn ),
    .B(\g_clb[2].u_clb.clr_b ),
    .Y(\g_clb[2].u_clb.g_cfg[0].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[2].u_clb.g_cfg[0].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[0]),
    .A2(\g_clb[2].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[2].u_clb.g_cfg[0].u_lo.qn ),
    .B1(\g_clb[2].u_clb.g_cfg[0].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[2].u_clb.g_cfg[1].u_hi.u_clr  (.A(\g_clb[2].u_clb.g_cfg[1].u_hi.qn ),
    .B(\g_clb[2].u_clb.clr_b ),
    .Y(\g_clb[2].u_clb.g_cfg[1].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[2].u_clb.g_cfg[1].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[1]),
    .A2(\g_clb[2].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[2].u_clb.g_cfg[1].u_hi.qn ),
    .B1(\g_clb[2].u_clb.g_cfg[1].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[2].u_clb.g_cfg[1].u_isel.u_clr  (.A(\g_clb[2].u_clb.g_cfg[1].u_isel.qn ),
    .B(\g_clb[2].u_clb.clr_b ),
    .Y(\g_clb[2].u_clb.g_cfg[1].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[2].u_clb.g_cfg[1].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[1]),
    .A2(\g_clb[2].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[2].u_clb.g_cfg[1].u_isel.qn ),
    .B1(\g_clb[2].u_clb.g_cfg[1].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[2].u_clb.g_cfg[1].u_lo.u_clr  (.A(\g_clb[2].u_clb.g_cfg[1].u_lo.qn ),
    .B(\g_clb[2].u_clb.clr_b ),
    .Y(\g_clb[2].u_clb.g_cfg[1].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[2].u_clb.g_cfg[1].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[1]),
    .A2(\g_clb[2].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[2].u_clb.g_cfg[1].u_lo.qn ),
    .B1(\g_clb[2].u_clb.g_cfg[1].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[2].u_clb.g_cfg[2].u_hi.u_clr  (.A(\g_clb[2].u_clb.g_cfg[2].u_hi.qn ),
    .B(\g_clb[2].u_clb.clr_b ),
    .Y(\g_clb[2].u_clb.g_cfg[2].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[2].u_clb.g_cfg[2].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[2]),
    .A2(\g_clb[2].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[2].u_clb.g_cfg[2].u_hi.qn ),
    .B1(\g_clb[2].u_clb.g_cfg[2].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[2].u_clb.g_cfg[2].u_isel.u_clr  (.A(\g_clb[2].u_clb.g_cfg[2].u_isel.qn ),
    .B(\g_clb[2].u_clb.clr_b ),
    .Y(\g_clb[2].u_clb.g_cfg[2].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[2].u_clb.g_cfg[2].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[2]),
    .A2(\g_clb[2].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[2].u_clb.g_cfg[2].u_isel.qn ),
    .B1(\g_clb[2].u_clb.g_cfg[2].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[2].u_clb.g_cfg[2].u_lo.u_clr  (.A(\g_clb[2].u_clb.g_cfg[2].u_lo.qn ),
    .B(\g_clb[2].u_clb.clr_b ),
    .Y(\g_clb[2].u_clb.g_cfg[2].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[2].u_clb.g_cfg[2].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[2]),
    .A2(\g_clb[2].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[2].u_clb.g_cfg[2].u_lo.qn ),
    .B1(\g_clb[2].u_clb.g_cfg[2].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[2].u_clb.g_cfg[3].u_hi.u_clr  (.A(\g_clb[2].u_clb.g_cfg[3].u_hi.qn ),
    .B(\g_clb[2].u_clb.clr_b ),
    .Y(\g_clb[2].u_clb.g_cfg[3].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[2].u_clb.g_cfg[3].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[3]),
    .A2(\g_clb[2].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[2].u_clb.g_cfg[3].u_hi.qn ),
    .B1(\g_clb[2].u_clb.g_cfg[3].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[2].u_clb.g_cfg[3].u_isel.u_clr  (.A(\g_clb[2].u_clb.g_cfg[3].u_isel.qn ),
    .B(\g_clb[2].u_clb.clr_b ),
    .Y(\g_clb[2].u_clb.g_cfg[3].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[2].u_clb.g_cfg[3].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[3]),
    .A2(\g_clb[2].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[2].u_clb.g_cfg[3].u_isel.qn ),
    .B1(\g_clb[2].u_clb.g_cfg[3].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[2].u_clb.g_cfg[3].u_lo.u_clr  (.A(\g_clb[2].u_clb.g_cfg[3].u_lo.qn ),
    .B(\g_clb[2].u_clb.clr_b ),
    .Y(\g_clb[2].u_clb.g_cfg[3].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[2].u_clb.g_cfg[3].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[3]),
    .A2(\g_clb[2].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[2].u_clb.g_cfg[3].u_lo.qn ),
    .B1(\g_clb[2].u_clb.g_cfg[3].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[2].u_clb.g_cfg[4].u_hi.u_clr  (.A(\g_clb[2].u_clb.g_cfg[4].u_hi.qn ),
    .B(\g_clb[2].u_clb.clr_b ),
    .Y(\g_clb[2].u_clb.g_cfg[4].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[2].u_clb.g_cfg[4].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[4]),
    .A2(\g_clb[2].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[2].u_clb.g_cfg[4].u_hi.qn ),
    .B1(\g_clb[2].u_clb.g_cfg[4].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[2].u_clb.g_cfg[4].u_isel.u_clr  (.A(\g_clb[2].u_clb.g_cfg[4].u_isel.qn ),
    .B(\g_clb[2].u_clb.clr_b ),
    .Y(\g_clb[2].u_clb.g_cfg[4].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[2].u_clb.g_cfg[4].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[4]),
    .A2(\g_clb[2].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[2].u_clb.g_cfg[4].u_isel.qn ),
    .B1(\g_clb[2].u_clb.g_cfg[4].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[2].u_clb.g_cfg[4].u_lo.u_clr  (.A(\g_clb[2].u_clb.g_cfg[4].u_lo.qn ),
    .B(\g_clb[2].u_clb.clr_b ),
    .Y(\g_clb[2].u_clb.g_cfg[4].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[2].u_clb.g_cfg[4].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[4]),
    .A2(\g_clb[2].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[2].u_clb.g_cfg[4].u_lo.qn ),
    .B1(\g_clb[2].u_clb.g_cfg[4].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[2].u_clb.g_cfg[5].u_hi.u_clr  (.A(\g_clb[2].u_clb.g_cfg[5].u_hi.qn ),
    .B(\g_clb[2].u_clb.clr_b ),
    .Y(\g_clb[2].u_clb.g_cfg[5].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[2].u_clb.g_cfg[5].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[5]),
    .A2(\g_clb[2].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[2].u_clb.g_cfg[5].u_hi.qn ),
    .B1(\g_clb[2].u_clb.g_cfg[5].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[2].u_clb.g_cfg[5].u_isel.u_clr  (.A(\g_clb[2].u_clb.g_cfg[5].u_isel.qn ),
    .B(\g_clb[2].u_clb.clr_b ),
    .Y(\g_clb[2].u_clb.g_cfg[5].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[2].u_clb.g_cfg[5].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[5]),
    .A2(\g_clb[2].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[2].u_clb.g_cfg[5].u_isel.qn ),
    .B1(\g_clb[2].u_clb.g_cfg[5].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[2].u_clb.g_cfg[5].u_lo.u_clr  (.A(\g_clb[2].u_clb.g_cfg[5].u_lo.qn ),
    .B(\g_clb[2].u_clb.clr_b ),
    .Y(\g_clb[2].u_clb.g_cfg[5].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[2].u_clb.g_cfg[5].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[5]),
    .A2(\g_clb[2].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[2].u_clb.g_cfg[5].u_lo.qn ),
    .B1(\g_clb[2].u_clb.g_cfg[5].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[2].u_clb.g_cfg[6].u_hi.u_clr  (.A(\g_clb[2].u_clb.g_cfg[6].u_hi.qn ),
    .B(\g_clb[2].u_clb.clr_b ),
    .Y(\g_clb[2].u_clb.g_cfg[6].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[2].u_clb.g_cfg[6].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[6]),
    .A2(\g_clb[2].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[2].u_clb.g_cfg[6].u_hi.qn ),
    .B1(\g_clb[2].u_clb.g_cfg[6].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[2].u_clb.g_cfg[6].u_isel.u_clr  (.A(\g_clb[2].u_clb.g_cfg[6].u_isel.qn ),
    .B(\g_clb[2].u_clb.clr_b ),
    .Y(\g_clb[2].u_clb.g_cfg[6].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[2].u_clb.g_cfg[6].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[6]),
    .A2(\g_clb[2].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[2].u_clb.g_cfg[6].u_isel.qn ),
    .B1(\g_clb[2].u_clb.g_cfg[6].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[2].u_clb.g_cfg[6].u_lo.u_clr  (.A(\g_clb[2].u_clb.g_cfg[6].u_lo.qn ),
    .B(\g_clb[2].u_clb.clr_b ),
    .Y(\g_clb[2].u_clb.g_cfg[6].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[2].u_clb.g_cfg[6].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[6]),
    .A2(\g_clb[2].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[2].u_clb.g_cfg[6].u_lo.qn ),
    .B1(\g_clb[2].u_clb.g_cfg[6].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[2].u_clb.g_cfg[7].u_hi.u_clr  (.A(\g_clb[2].u_clb.g_cfg[7].u_hi.qn ),
    .B(\g_clb[2].u_clb.clr_b ),
    .Y(\g_clb[2].u_clb.g_cfg[7].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[2].u_clb.g_cfg[7].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[7]),
    .A2(\g_clb[2].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[2].u_clb.g_cfg[7].u_hi.qn ),
    .B1(\g_clb[2].u_clb.g_cfg[7].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[2].u_clb.g_cfg[7].u_isel.u_clr  (.A(\g_clb[2].u_clb.g_cfg[7].u_isel.qn ),
    .B(\g_clb[2].u_clb.clr_b ),
    .Y(\g_clb[2].u_clb.g_cfg[7].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[2].u_clb.g_cfg[7].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[7]),
    .A2(\g_clb[2].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[2].u_clb.g_cfg[7].u_isel.qn ),
    .B1(\g_clb[2].u_clb.g_cfg[7].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[2].u_clb.g_cfg[7].u_lo.u_clr  (.A(\g_clb[2].u_clb.g_cfg[7].u_lo.qn ),
    .B(\g_clb[2].u_clb.clr_b ),
    .Y(\g_clb[2].u_clb.g_cfg[7].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[2].u_clb.g_cfg[7].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[7]),
    .A2(\g_clb[2].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[2].u_clb.g_cfg[7].u_lo.qn ),
    .B1(\g_clb[2].u_clb.g_cfg[7].u_lo.q ));
 sg13cmos5l_mux4_1 \g_clb[2].u_clb.g_in[0].u_imux.u_mux  (.S0(\g_clb[2].u_clb.g_cfg[0].u_isel.q ),
    .A0(\g_clb[2].u_clb.q ),
    .A1(\g_clb[1].u_clb.out ),
    .A2(\g_clb[0].src[2] ),
    .A3(\g_clb[0].src[14] ),
    .S1(\g_clb[2].u_clb.g_cfg[1].u_isel.q ),
    .X(\g_clb[2].u_clb.g_in[0].u_imux.y ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[2].u_clb.g_in[1].u_imux.u_mux  (.S0(\g_clb[2].u_clb.g_cfg[2].u_isel.q ),
    .A0(\g_clb[1].u_clb.q ),
    .A1(\g_clb[0].u_clb.out ),
    .A2(\g_clb[0].src[11] ),
    .A3(\g_clb[0].src[2] ),
    .S1(\g_clb[2].u_clb.g_cfg[3].u_isel.q ),
    .X(\g_clb[2].u_clb.g_in[1].u_imux.y ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[2].u_clb.g_in[2].u_imux.u_mux  (.S0(\g_clb[2].u_clb.g_cfg[4].u_isel.q ),
    .A0(\g_clb[0].src[0] ),
    .A1(q_below[3]),
    .A2(\g_clb[0].src[10] ),
    .A3(\g_clb[0].src[11] ),
    .S1(\g_clb[2].u_clb.g_cfg[5].u_isel.q ),
    .X(\g_clb[2].u_clb.g_in[2].u_imux.y ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[2].u_clb.g_in[3].u_imux.u_mux  (.S0(\g_clb[2].u_clb.g_cfg[6].u_isel.q ),
    .A0(q_below[3]),
    .A1(q_below[2]),
    .A2(\g_clb[0].src[14] ),
    .A3(\g_clb[0].src[10] ),
    .S1(\g_clb[2].u_clb.g_cfg[7].u_isel.q ),
    .X(\g_clb[2].u_clb.g_in[3].u_imux.y ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_2 \g_clb[2].u_clb.u_clr_b.genblk1.g_2.u_buf  (.A(clr),
    .X(\g_clb[2].u_clb.clr_b ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dfrbpq_1 \g_clb[2].u_clb.u_ff  (.RESET_B(rst_n),
    .VSS(VGND),
    .VDD(VPWR),
    .D(\g_clb[2].u_clb.lut_out ),
    .Q(\g_clb[2].u_clb.q ),
    .CLK(clk));
 sg13cmos5l_mux4_1 \g_clb[2].u_clb.u_lut.g_2.g_mux[0].u_mux  (.S0(\g_clb[2].u_clb.g_in[0].u_imux.y ),
    .A0(\g_clb[2].u_clb.g_cfg[0].u_lo.q ),
    .A1(\g_clb[2].u_clb.g_cfg[1].u_lo.q ),
    .A2(\g_clb[2].u_clb.g_cfg[2].u_lo.q ),
    .A3(\g_clb[2].u_clb.g_cfg[3].u_lo.q ),
    .S1(\g_clb[2].u_clb.g_in[1].u_imux.y ),
    .X(\g_clb[2].u_clb.u_lut.m[0] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[2].u_clb.u_lut.g_2.g_mux[1].u_mux  (.S0(\g_clb[2].u_clb.g_in[0].u_imux.y ),
    .A0(\g_clb[2].u_clb.g_cfg[4].u_lo.q ),
    .A1(\g_clb[2].u_clb.g_cfg[5].u_lo.q ),
    .A2(\g_clb[2].u_clb.g_cfg[6].u_lo.q ),
    .A3(\g_clb[2].u_clb.g_cfg[7].u_lo.q ),
    .S1(\g_clb[2].u_clb.g_in[1].u_imux.y ),
    .X(\g_clb[2].u_clb.u_lut.m[1] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[2].u_clb.u_lut.g_2.g_mux[2].u_mux  (.S0(\g_clb[2].u_clb.g_in[0].u_imux.y ),
    .A0(\g_clb[2].u_clb.g_cfg[0].u_hi.q ),
    .A1(\g_clb[2].u_clb.g_cfg[1].u_hi.q ),
    .A2(\g_clb[2].u_clb.g_cfg[2].u_hi.q ),
    .A3(\g_clb[2].u_clb.g_cfg[3].u_hi.q ),
    .S1(\g_clb[2].u_clb.g_in[1].u_imux.y ),
    .X(\g_clb[2].u_clb.u_lut.m[2] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[2].u_clb.u_lut.g_2.g_mux[3].u_mux  (.S0(\g_clb[2].u_clb.g_in[0].u_imux.y ),
    .A0(\g_clb[2].u_clb.g_cfg[4].u_hi.q ),
    .A1(\g_clb[2].u_clb.g_cfg[5].u_hi.q ),
    .A2(\g_clb[2].u_clb.g_cfg[6].u_hi.q ),
    .A3(\g_clb[2].u_clb.g_cfg[7].u_hi.q ),
    .S1(\g_clb[2].u_clb.g_in[1].u_imux.y ),
    .X(\g_clb[2].u_clb.u_lut.m[3] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[2].u_clb.u_lut.u_mux  (.S0(\g_clb[2].u_clb.g_in[2].u_imux.y ),
    .A0(\g_clb[2].u_clb.u_lut.m[0] ),
    .A1(\g_clb[2].u_clb.u_lut.m[1] ),
    .A2(\g_clb[2].u_clb.u_lut.m[2] ),
    .A3(\g_clb[2].u_clb.u_lut.m[3] ),
    .S1(\g_clb[2].u_clb.g_in[3].u_imux.y ),
    .X(\g_clb[2].u_clb.lut_out ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_1 \g_clb[2].u_clb.u_omux  (.A0(\g_clb[2].u_clb.lut_out ),
    .A1(\g_clb[2].u_clb.q ),
    .S(\g_cfg[17].u_bit.q ),
    .X(\g_clb[2].u_clb.out ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_nor2_1 \g_clb[3].u_clb.g_cfg[0].u_hi.u_clr  (.A(\g_clb[3].u_clb.g_cfg[0].u_hi.qn ),
    .B(\g_clb[3].u_clb.clr_b ),
    .Y(\g_clb[3].u_clb.g_cfg[0].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[3].u_clb.g_cfg[0].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[0]),
    .A2(\g_clb[3].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[3].u_clb.g_cfg[0].u_hi.qn ),
    .B1(\g_clb[3].u_clb.g_cfg[0].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[3].u_clb.g_cfg[0].u_isel.u_clr  (.A(\g_clb[3].u_clb.g_cfg[0].u_isel.qn ),
    .B(\g_clb[3].u_clb.clr_b ),
    .Y(\g_clb[3].u_clb.g_cfg[0].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[3].u_clb.g_cfg[0].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[0]),
    .A2(\g_clb[3].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[3].u_clb.g_cfg[0].u_isel.qn ),
    .B1(\g_clb[3].u_clb.g_cfg[0].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[3].u_clb.g_cfg[0].u_lo.u_clr  (.A(\g_clb[3].u_clb.g_cfg[0].u_lo.qn ),
    .B(\g_clb[3].u_clb.clr_b ),
    .Y(\g_clb[3].u_clb.g_cfg[0].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[3].u_clb.g_cfg[0].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[0]),
    .A2(\g_clb[3].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[3].u_clb.g_cfg[0].u_lo.qn ),
    .B1(\g_clb[3].u_clb.g_cfg[0].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[3].u_clb.g_cfg[1].u_hi.u_clr  (.A(\g_clb[3].u_clb.g_cfg[1].u_hi.qn ),
    .B(\g_clb[3].u_clb.clr_b ),
    .Y(\g_clb[3].u_clb.g_cfg[1].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[3].u_clb.g_cfg[1].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[1]),
    .A2(\g_clb[3].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[3].u_clb.g_cfg[1].u_hi.qn ),
    .B1(\g_clb[3].u_clb.g_cfg[1].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[3].u_clb.g_cfg[1].u_isel.u_clr  (.A(\g_clb[3].u_clb.g_cfg[1].u_isel.qn ),
    .B(\g_clb[3].u_clb.clr_b ),
    .Y(\g_clb[3].u_clb.g_cfg[1].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[3].u_clb.g_cfg[1].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[1]),
    .A2(\g_clb[3].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[3].u_clb.g_cfg[1].u_isel.qn ),
    .B1(\g_clb[3].u_clb.g_cfg[1].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[3].u_clb.g_cfg[1].u_lo.u_clr  (.A(\g_clb[3].u_clb.g_cfg[1].u_lo.qn ),
    .B(\g_clb[3].u_clb.clr_b ),
    .Y(\g_clb[3].u_clb.g_cfg[1].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[3].u_clb.g_cfg[1].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[1]),
    .A2(\g_clb[3].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[3].u_clb.g_cfg[1].u_lo.qn ),
    .B1(\g_clb[3].u_clb.g_cfg[1].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[3].u_clb.g_cfg[2].u_hi.u_clr  (.A(\g_clb[3].u_clb.g_cfg[2].u_hi.qn ),
    .B(\g_clb[3].u_clb.clr_b ),
    .Y(\g_clb[3].u_clb.g_cfg[2].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[3].u_clb.g_cfg[2].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[2]),
    .A2(\g_clb[3].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[3].u_clb.g_cfg[2].u_hi.qn ),
    .B1(\g_clb[3].u_clb.g_cfg[2].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[3].u_clb.g_cfg[2].u_isel.u_clr  (.A(\g_clb[3].u_clb.g_cfg[2].u_isel.qn ),
    .B(\g_clb[3].u_clb.clr_b ),
    .Y(\g_clb[3].u_clb.g_cfg[2].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[3].u_clb.g_cfg[2].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[2]),
    .A2(\g_clb[3].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[3].u_clb.g_cfg[2].u_isel.qn ),
    .B1(\g_clb[3].u_clb.g_cfg[2].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[3].u_clb.g_cfg[2].u_lo.u_clr  (.A(\g_clb[3].u_clb.g_cfg[2].u_lo.qn ),
    .B(\g_clb[3].u_clb.clr_b ),
    .Y(\g_clb[3].u_clb.g_cfg[2].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[3].u_clb.g_cfg[2].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[2]),
    .A2(\g_clb[3].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[3].u_clb.g_cfg[2].u_lo.qn ),
    .B1(\g_clb[3].u_clb.g_cfg[2].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[3].u_clb.g_cfg[3].u_hi.u_clr  (.A(\g_clb[3].u_clb.g_cfg[3].u_hi.qn ),
    .B(\g_clb[3].u_clb.clr_b ),
    .Y(\g_clb[3].u_clb.g_cfg[3].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[3].u_clb.g_cfg[3].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[3]),
    .A2(\g_clb[3].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[3].u_clb.g_cfg[3].u_hi.qn ),
    .B1(\g_clb[3].u_clb.g_cfg[3].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[3].u_clb.g_cfg[3].u_isel.u_clr  (.A(\g_clb[3].u_clb.g_cfg[3].u_isel.qn ),
    .B(\g_clb[3].u_clb.clr_b ),
    .Y(\g_clb[3].u_clb.g_cfg[3].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[3].u_clb.g_cfg[3].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[3]),
    .A2(\g_clb[3].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[3].u_clb.g_cfg[3].u_isel.qn ),
    .B1(\g_clb[3].u_clb.g_cfg[3].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[3].u_clb.g_cfg[3].u_lo.u_clr  (.A(\g_clb[3].u_clb.g_cfg[3].u_lo.qn ),
    .B(\g_clb[3].u_clb.clr_b ),
    .Y(\g_clb[3].u_clb.g_cfg[3].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[3].u_clb.g_cfg[3].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[3]),
    .A2(\g_clb[3].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[3].u_clb.g_cfg[3].u_lo.qn ),
    .B1(\g_clb[3].u_clb.g_cfg[3].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[3].u_clb.g_cfg[4].u_hi.u_clr  (.A(\g_clb[3].u_clb.g_cfg[4].u_hi.qn ),
    .B(\g_clb[3].u_clb.clr_b ),
    .Y(\g_clb[3].u_clb.g_cfg[4].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[3].u_clb.g_cfg[4].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[4]),
    .A2(\g_clb[3].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[3].u_clb.g_cfg[4].u_hi.qn ),
    .B1(\g_clb[3].u_clb.g_cfg[4].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[3].u_clb.g_cfg[4].u_isel.u_clr  (.A(\g_clb[3].u_clb.g_cfg[4].u_isel.qn ),
    .B(\g_clb[3].u_clb.clr_b ),
    .Y(\g_clb[3].u_clb.g_cfg[4].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[3].u_clb.g_cfg[4].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[4]),
    .A2(\g_clb[3].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[3].u_clb.g_cfg[4].u_isel.qn ),
    .B1(\g_clb[3].u_clb.g_cfg[4].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[3].u_clb.g_cfg[4].u_lo.u_clr  (.A(\g_clb[3].u_clb.g_cfg[4].u_lo.qn ),
    .B(\g_clb[3].u_clb.clr_b ),
    .Y(\g_clb[3].u_clb.g_cfg[4].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[3].u_clb.g_cfg[4].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[4]),
    .A2(\g_clb[3].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[3].u_clb.g_cfg[4].u_lo.qn ),
    .B1(\g_clb[3].u_clb.g_cfg[4].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[3].u_clb.g_cfg[5].u_hi.u_clr  (.A(\g_clb[3].u_clb.g_cfg[5].u_hi.qn ),
    .B(\g_clb[3].u_clb.clr_b ),
    .Y(\g_clb[3].u_clb.g_cfg[5].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[3].u_clb.g_cfg[5].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[5]),
    .A2(\g_clb[3].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[3].u_clb.g_cfg[5].u_hi.qn ),
    .B1(\g_clb[3].u_clb.g_cfg[5].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[3].u_clb.g_cfg[5].u_isel.u_clr  (.A(\g_clb[3].u_clb.g_cfg[5].u_isel.qn ),
    .B(\g_clb[3].u_clb.clr_b ),
    .Y(\g_clb[3].u_clb.g_cfg[5].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[3].u_clb.g_cfg[5].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[5]),
    .A2(\g_clb[3].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[3].u_clb.g_cfg[5].u_isel.qn ),
    .B1(\g_clb[3].u_clb.g_cfg[5].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[3].u_clb.g_cfg[5].u_lo.u_clr  (.A(\g_clb[3].u_clb.g_cfg[5].u_lo.qn ),
    .B(\g_clb[3].u_clb.clr_b ),
    .Y(\g_clb[3].u_clb.g_cfg[5].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[3].u_clb.g_cfg[5].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[5]),
    .A2(\g_clb[3].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[3].u_clb.g_cfg[5].u_lo.qn ),
    .B1(\g_clb[3].u_clb.g_cfg[5].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[3].u_clb.g_cfg[6].u_hi.u_clr  (.A(\g_clb[3].u_clb.g_cfg[6].u_hi.qn ),
    .B(\g_clb[3].u_clb.clr_b ),
    .Y(\g_clb[3].u_clb.g_cfg[6].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[3].u_clb.g_cfg[6].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[6]),
    .A2(\g_clb[3].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[3].u_clb.g_cfg[6].u_hi.qn ),
    .B1(\g_clb[3].u_clb.g_cfg[6].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[3].u_clb.g_cfg[6].u_isel.u_clr  (.A(\g_clb[3].u_clb.g_cfg[6].u_isel.qn ),
    .B(\g_clb[3].u_clb.clr_b ),
    .Y(\g_clb[3].u_clb.g_cfg[6].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[3].u_clb.g_cfg[6].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[6]),
    .A2(\g_clb[3].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[3].u_clb.g_cfg[6].u_isel.qn ),
    .B1(\g_clb[3].u_clb.g_cfg[6].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[3].u_clb.g_cfg[6].u_lo.u_clr  (.A(\g_clb[3].u_clb.g_cfg[6].u_lo.qn ),
    .B(\g_clb[3].u_clb.clr_b ),
    .Y(\g_clb[3].u_clb.g_cfg[6].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[3].u_clb.g_cfg[6].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[6]),
    .A2(\g_clb[3].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[3].u_clb.g_cfg[6].u_lo.qn ),
    .B1(\g_clb[3].u_clb.g_cfg[6].u_lo.q ));
 sg13cmos5l_nor2_1 \g_clb[3].u_clb.g_cfg[7].u_hi.u_clr  (.A(\g_clb[3].u_clb.g_cfg[7].u_hi.qn ),
    .B(\g_clb[3].u_clb.clr_b ),
    .Y(\g_clb[3].u_clb.g_cfg[7].u_hi.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[3].u_clb.g_cfg[7].u_hi.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[7]),
    .A2(\g_clb[3].u_clb.g_cfg[0].u_hi.wl ),
    .Y(\g_clb[3].u_clb.g_cfg[7].u_hi.qn ),
    .B1(\g_clb[3].u_clb.g_cfg[7].u_hi.q ));
 sg13cmos5l_nor2_1 \g_clb[3].u_clb.g_cfg[7].u_isel.u_clr  (.A(\g_clb[3].u_clb.g_cfg[7].u_isel.qn ),
    .B(\g_clb[3].u_clb.clr_b ),
    .Y(\g_clb[3].u_clb.g_cfg[7].u_isel.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[3].u_clb.g_cfg[7].u_isel.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[7]),
    .A2(\g_clb[3].u_clb.g_cfg[0].u_isel.wl ),
    .Y(\g_clb[3].u_clb.g_cfg[7].u_isel.qn ),
    .B1(\g_clb[3].u_clb.g_cfg[7].u_isel.q ));
 sg13cmos5l_nor2_1 \g_clb[3].u_clb.g_cfg[7].u_lo.u_clr  (.A(\g_clb[3].u_clb.g_cfg[7].u_lo.qn ),
    .B(\g_clb[3].u_clb.clr_b ),
    .Y(\g_clb[3].u_clb.g_cfg[7].u_lo.q ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_a21oi_1 \g_clb[3].u_clb.g_cfg[7].u_lo.u_set  (.VSS(VGND),
    .VDD(VPWR),
    .A1(d[7]),
    .A2(\g_clb[3].u_clb.g_cfg[0].u_lo.wl ),
    .Y(\g_clb[3].u_clb.g_cfg[7].u_lo.qn ),
    .B1(\g_clb[3].u_clb.g_cfg[7].u_lo.q ));
 sg13cmos5l_mux4_1 \g_clb[3].u_clb.g_in[0].u_imux.u_mux  (.S0(\g_clb[3].u_clb.g_cfg[0].u_isel.q ),
    .A0(\g_clb[3].u_clb.q ),
    .A1(\g_clb[2].u_clb.out ),
    .A2(\g_clb[0].src[2] ),
    .A3(\g_clb[0].src[14] ),
    .S1(\g_clb[3].u_clb.g_cfg[1].u_isel.q ),
    .X(\g_clb[3].u_clb.g_in[0].u_imux.y ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[3].u_clb.g_in[1].u_imux.u_mux  (.S0(\g_clb[3].u_clb.g_cfg[2].u_isel.q ),
    .A0(\g_clb[2].u_clb.q ),
    .A1(\g_clb[1].u_clb.out ),
    .A2(\g_clb[0].src[11] ),
    .A3(\g_clb[0].src[2] ),
    .S1(\g_clb[3].u_clb.g_cfg[3].u_isel.q ),
    .X(\g_clb[3].u_clb.g_in[1].u_imux.y ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[3].u_clb.g_in[2].u_imux.u_mux  (.S0(\g_clb[3].u_clb.g_cfg[4].u_isel.q ),
    .A0(\g_clb[1].u_clb.q ),
    .A1(\g_clb[0].u_clb.out ),
    .A2(\g_clb[0].src[10] ),
    .A3(\g_clb[0].src[11] ),
    .S1(\g_clb[3].u_clb.g_cfg[5].u_isel.q ),
    .X(\g_clb[3].u_clb.g_in[2].u_imux.y ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[3].u_clb.g_in[3].u_imux.u_mux  (.S0(\g_clb[3].u_clb.g_cfg[6].u_isel.q ),
    .A0(\g_clb[0].src[0] ),
    .A1(q_below[3]),
    .A2(\g_clb[0].src[14] ),
    .A3(\g_clb[0].src[10] ),
    .S1(\g_clb[3].u_clb.g_cfg[7].u_isel.q ),
    .X(\g_clb[3].u_clb.g_in[3].u_imux.y ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_2 \g_clb[3].u_clb.u_clr_b.genblk1.g_2.u_buf  (.A(clr),
    .X(\g_clb[3].u_clb.clr_b ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_dfrbpq_1 \g_clb[3].u_clb.u_ff  (.RESET_B(rst_n),
    .VSS(VGND),
    .VDD(VPWR),
    .D(\g_clb[3].u_clb.lut_out ),
    .Q(\g_clb[3].u_clb.q ),
    .CLK(clk));
 sg13cmos5l_mux4_1 \g_clb[3].u_clb.u_lut.g_2.g_mux[0].u_mux  (.S0(\g_clb[3].u_clb.g_in[0].u_imux.y ),
    .A0(\g_clb[3].u_clb.g_cfg[0].u_lo.q ),
    .A1(\g_clb[3].u_clb.g_cfg[1].u_lo.q ),
    .A2(\g_clb[3].u_clb.g_cfg[2].u_lo.q ),
    .A3(\g_clb[3].u_clb.g_cfg[3].u_lo.q ),
    .S1(\g_clb[3].u_clb.g_in[1].u_imux.y ),
    .X(\g_clb[3].u_clb.u_lut.m[0] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[3].u_clb.u_lut.g_2.g_mux[1].u_mux  (.S0(\g_clb[3].u_clb.g_in[0].u_imux.y ),
    .A0(\g_clb[3].u_clb.g_cfg[4].u_lo.q ),
    .A1(\g_clb[3].u_clb.g_cfg[5].u_lo.q ),
    .A2(\g_clb[3].u_clb.g_cfg[6].u_lo.q ),
    .A3(\g_clb[3].u_clb.g_cfg[7].u_lo.q ),
    .S1(\g_clb[3].u_clb.g_in[1].u_imux.y ),
    .X(\g_clb[3].u_clb.u_lut.m[1] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[3].u_clb.u_lut.g_2.g_mux[2].u_mux  (.S0(\g_clb[3].u_clb.g_in[0].u_imux.y ),
    .A0(\g_clb[3].u_clb.g_cfg[0].u_hi.q ),
    .A1(\g_clb[3].u_clb.g_cfg[1].u_hi.q ),
    .A2(\g_clb[3].u_clb.g_cfg[2].u_hi.q ),
    .A3(\g_clb[3].u_clb.g_cfg[3].u_hi.q ),
    .S1(\g_clb[3].u_clb.g_in[1].u_imux.y ),
    .X(\g_clb[3].u_clb.u_lut.m[2] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[3].u_clb.u_lut.g_2.g_mux[3].u_mux  (.S0(\g_clb[3].u_clb.g_in[0].u_imux.y ),
    .A0(\g_clb[3].u_clb.g_cfg[4].u_hi.q ),
    .A1(\g_clb[3].u_clb.g_cfg[5].u_hi.q ),
    .A2(\g_clb[3].u_clb.g_cfg[6].u_hi.q ),
    .A3(\g_clb[3].u_clb.g_cfg[7].u_hi.q ),
    .S1(\g_clb[3].u_clb.g_in[1].u_imux.y ),
    .X(\g_clb[3].u_clb.u_lut.m[3] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_clb[3].u_clb.u_lut.u_mux  (.S0(\g_clb[3].u_clb.g_in[2].u_imux.y ),
    .A0(\g_clb[3].u_clb.u_lut.m[0] ),
    .A1(\g_clb[3].u_clb.u_lut.m[1] ),
    .A2(\g_clb[3].u_clb.u_lut.m[2] ),
    .A3(\g_clb[3].u_clb.u_lut.m[3] ),
    .S1(\g_clb[3].u_clb.g_in[3].u_imux.y ),
    .X(\g_clb[3].u_clb.lut_out ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_1 \g_clb[3].u_clb.u_omux  (.A0(\g_clb[3].u_clb.lut_out ),
    .A1(\g_clb[3].u_clb.q ),
    .S(\g_cfg[23].u_bit.q ),
    .X(\g_clb[3].u_clb.out ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_1 \g_line[0].u_high  (.A0(ex[8]),
    .A1(ex[9]),
    .S(\g_cfg[0].u_bit.q ),
    .X(\g_line[0].high ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_2 \g_line[0].u_line  (.A0(\g_line[0].low ),
    .A1(\g_line[0].high ),
    .S(\g_cfg[4].u_bit.q ),
    .X(\g_clb[0].src[14] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_line[0].u_low.g_2.g_mux[0].u_mux  (.S0(\g_cfg[0].u_bit.q ),
    .A0(ui[0]),
    .A1(ui[1]),
    .A2(ui[2]),
    .A3(ui[3]),
    .S1(\g_cfg[1].u_bit.q ),
    .X(\g_line[0].u_low.m[0] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_line[0].u_low.g_2.g_mux[1].u_mux  (.S0(\g_cfg[0].u_bit.q ),
    .A0(ui[4]),
    .A1(ui[5]),
    .A2(ui[6]),
    .A3(ui[7]),
    .S1(\g_cfg[1].u_bit.q ),
    .X(\g_line[0].u_low.m[1] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_line[0].u_low.g_2.g_mux[2].u_mux  (.S0(\g_cfg[0].u_bit.q ),
    .A0(ex[0]),
    .A1(ex[1]),
    .A2(ex[2]),
    .A3(ex[3]),
    .S1(\g_cfg[1].u_bit.q ),
    .X(\g_line[0].u_low.m[2] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_line[0].u_low.g_2.g_mux[3].u_mux  (.S0(\g_cfg[0].u_bit.q ),
    .A0(ex[4]),
    .A1(ex[5]),
    .A2(ex[6]),
    .A3(ex[7]),
    .S1(\g_cfg[1].u_bit.q ),
    .X(\g_line[0].u_low.m[3] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_line[0].u_low.u_mux  (.S0(\g_cfg[2].u_bit.q ),
    .A0(\g_line[0].u_low.m[0] ),
    .A1(\g_line[0].u_low.m[1] ),
    .A2(\g_line[0].u_low.m[2] ),
    .A3(\g_line[0].u_low.m[3] ),
    .S1(\g_cfg[3].u_bit.q ),
    .X(\g_line[0].low ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_1 \g_line[1].u_high  (.A0(ex[8]),
    .A1(ex[9]),
    .S(\g_cfg[6].u_bit.q ),
    .X(\g_line[1].high ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_2 \g_line[1].u_line  (.A0(\g_line[1].low ),
    .A1(\g_line[1].high ),
    .S(\g_cfg[10].u_bit.q ),
    .X(\g_clb[0].src[2] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_line[1].u_low.g_2.g_mux[0].u_mux  (.S0(\g_cfg[6].u_bit.q ),
    .A0(ui[0]),
    .A1(ui[1]),
    .A2(ui[2]),
    .A3(ui[3]),
    .S1(\g_cfg[7].u_bit.q ),
    .X(\g_line[1].u_low.m[0] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_line[1].u_low.g_2.g_mux[1].u_mux  (.S0(\g_cfg[6].u_bit.q ),
    .A0(ui[4]),
    .A1(ui[5]),
    .A2(ui[6]),
    .A3(ui[7]),
    .S1(\g_cfg[7].u_bit.q ),
    .X(\g_line[1].u_low.m[1] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_line[1].u_low.g_2.g_mux[2].u_mux  (.S0(\g_cfg[6].u_bit.q ),
    .A0(ex[0]),
    .A1(ex[1]),
    .A2(ex[2]),
    .A3(ex[3]),
    .S1(\g_cfg[7].u_bit.q ),
    .X(\g_line[1].u_low.m[2] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_line[1].u_low.g_2.g_mux[3].u_mux  (.S0(\g_cfg[6].u_bit.q ),
    .A0(ex[4]),
    .A1(ex[5]),
    .A2(ex[6]),
    .A3(ex[7]),
    .S1(\g_cfg[7].u_bit.q ),
    .X(\g_line[1].u_low.m[3] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_line[1].u_low.u_mux  (.S0(\g_cfg[8].u_bit.q ),
    .A0(\g_line[1].u_low.m[0] ),
    .A1(\g_line[1].u_low.m[1] ),
    .A2(\g_line[1].u_low.m[2] ),
    .A3(\g_line[1].u_low.m[3] ),
    .S1(\g_cfg[9].u_bit.q ),
    .X(\g_line[1].low ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_1 \g_line[2].u_high  (.A0(ex[8]),
    .A1(ex[9]),
    .S(\g_cfg[12].u_bit.q ),
    .X(\g_line[2].high ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_2 \g_line[2].u_line  (.A0(\g_line[2].low ),
    .A1(\g_line[2].high ),
    .S(\g_cfg[16].u_bit.q ),
    .X(\g_clb[0].src[11] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_line[2].u_low.g_2.g_mux[0].u_mux  (.S0(\g_cfg[12].u_bit.q ),
    .A0(ui[0]),
    .A1(ui[1]),
    .A2(ui[2]),
    .A3(ui[3]),
    .S1(\g_cfg[13].u_bit.q ),
    .X(\g_line[2].u_low.m[0] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_line[2].u_low.g_2.g_mux[1].u_mux  (.S0(\g_cfg[12].u_bit.q ),
    .A0(ui[4]),
    .A1(ui[5]),
    .A2(ui[6]),
    .A3(ui[7]),
    .S1(\g_cfg[13].u_bit.q ),
    .X(\g_line[2].u_low.m[1] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_line[2].u_low.g_2.g_mux[2].u_mux  (.S0(\g_cfg[12].u_bit.q ),
    .A0(ex[0]),
    .A1(ex[1]),
    .A2(ex[2]),
    .A3(ex[3]),
    .S1(\g_cfg[13].u_bit.q ),
    .X(\g_line[2].u_low.m[2] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_line[2].u_low.g_2.g_mux[3].u_mux  (.S0(\g_cfg[12].u_bit.q ),
    .A0(ex[4]),
    .A1(ex[5]),
    .A2(ex[6]),
    .A3(ex[7]),
    .S1(\g_cfg[13].u_bit.q ),
    .X(\g_line[2].u_low.m[3] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_line[2].u_low.u_mux  (.S0(\g_cfg[14].u_bit.q ),
    .A0(\g_line[2].u_low.m[0] ),
    .A1(\g_line[2].u_low.m[1] ),
    .A2(\g_line[2].u_low.m[2] ),
    .A3(\g_line[2].u_low.m[3] ),
    .S1(\g_cfg[15].u_bit.q ),
    .X(\g_line[2].low ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_1 \g_line[3].u_high  (.A0(ex[8]),
    .A1(ex[9]),
    .S(\g_cfg[18].u_bit.q ),
    .X(\g_line[3].high ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux2_2 \g_line[3].u_line  (.A0(\g_line[3].low ),
    .A1(\g_line[3].high ),
    .S(\g_cfg[22].u_bit.q ),
    .X(\g_clb[0].src[10] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_line[3].u_low.g_2.g_mux[0].u_mux  (.S0(\g_cfg[18].u_bit.q ),
    .A0(ui[0]),
    .A1(ui[1]),
    .A2(ui[2]),
    .A3(ui[3]),
    .S1(\g_cfg[19].u_bit.q ),
    .X(\g_line[3].u_low.m[0] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_line[3].u_low.g_2.g_mux[1].u_mux  (.S0(\g_cfg[18].u_bit.q ),
    .A0(ui[4]),
    .A1(ui[5]),
    .A2(ui[6]),
    .A3(ui[7]),
    .S1(\g_cfg[19].u_bit.q ),
    .X(\g_line[3].u_low.m[1] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_line[3].u_low.g_2.g_mux[2].u_mux  (.S0(\g_cfg[18].u_bit.q ),
    .A0(ex[0]),
    .A1(ex[1]),
    .A2(ex[2]),
    .A3(ex[3]),
    .S1(\g_cfg[19].u_bit.q ),
    .X(\g_line[3].u_low.m[2] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_line[3].u_low.g_2.g_mux[3].u_mux  (.S0(\g_cfg[18].u_bit.q ),
    .A0(ex[4]),
    .A1(ex[5]),
    .A2(ex[6]),
    .A3(ex[7]),
    .S1(\g_cfg[19].u_bit.q ),
    .X(\g_line[3].u_low.m[3] ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_mux4_1 \g_line[3].u_low.u_mux  (.S0(\g_cfg[20].u_bit.q ),
    .A0(\g_line[3].u_low.m[0] ),
    .A1(\g_line[3].u_low.m[1] ),
    .A2(\g_line[3].u_low.m[2] ),
    .A3(\g_line[3].u_low.m[3] ),
    .S1(\g_cfg[21].u_bit.q ),
    .X(\g_line[3].low ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_nor2_1 \g_wl[0].u_wl  (.A(group_n),
    .B(word_n[0]),
    .Y(\g_clb[0].u_clb.g_cfg[0].u_lo.wl ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_nor2_1 \g_wl[10].u_wl  (.A(group_n),
    .B(word_n[10]),
    .Y(\g_clb[3].u_clb.g_cfg[0].u_hi.wl ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_nor2_1 \g_wl[11].u_wl  (.A(group_n),
    .B(word_n[11]),
    .Y(\g_clb[3].u_clb.g_cfg[0].u_isel.wl ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_nor2_1 \g_wl[12].u_wl  (.A(group_n),
    .B(word_n[12]),
    .Y(\g_cfg[0].u_bit.wl ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_nor2_1 \g_wl[13].u_wl  (.A(group_n),
    .B(word_n[13]),
    .Y(\g_cfg[10].u_bit.wl ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_nor2_1 \g_wl[14].u_wl  (.A(group_n),
    .B(word_n[14]),
    .Y(\g_cfg[16].u_bit.wl ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_nor2_1 \g_wl[1].u_wl  (.A(group_n),
    .B(word_n[1]),
    .Y(\g_clb[0].u_clb.g_cfg[0].u_hi.wl ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_nor2_1 \g_wl[2].u_wl  (.A(group_n),
    .B(word_n[2]),
    .Y(\g_clb[0].u_clb.g_cfg[0].u_isel.wl ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_nor2_1 \g_wl[3].u_wl  (.A(group_n),
    .B(word_n[3]),
    .Y(\g_clb[1].u_clb.g_cfg[0].u_lo.wl ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_nor2_1 \g_wl[4].u_wl  (.A(group_n),
    .B(word_n[4]),
    .Y(\g_clb[1].u_clb.g_cfg[0].u_hi.wl ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_nor2_1 \g_wl[5].u_wl  (.A(group_n),
    .B(word_n[5]),
    .Y(\g_clb[1].u_clb.g_cfg[0].u_isel.wl ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_nor2_1 \g_wl[6].u_wl  (.A(group_n),
    .B(word_n[6]),
    .Y(\g_clb[2].u_clb.g_cfg[0].u_lo.wl ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_nor2_1 \g_wl[7].u_wl  (.A(group_n),
    .B(word_n[7]),
    .Y(\g_clb[2].u_clb.g_cfg[0].u_hi.wl ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_nor2_1 \g_wl[8].u_wl  (.A(group_n),
    .B(word_n[8]),
    .Y(\g_clb[2].u_clb.g_cfg[0].u_isel.wl ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_nor2_1 \g_wl[9].u_wl  (.A(group_n),
    .B(word_n[9]),
    .Y(\g_clb[3].u_clb.g_cfg[0].u_lo.wl ),
    .VDD(VPWR),
    .VSS(VGND));
 sg13cmos5l_buf_2 \u_clr_b.genblk1.g_2.u_buf  (.A(clr),
    .X(clr_b),
    .VDD(VPWR),
    .VSS(VGND));
endmodule
