/*
 * Copyright (c) 2026 Samuel Darrall
 * SPDX-License-Identifier: Apache-2.0
 *
 * tlablab_ufpga_clb: one uFPGA configurable logic block, hardened as its own
 * macro (macros/clb/).
 *
 *   - 4:1 input multiplexer on each of the 4 LUT inputs
 *   - 4-input LUT
 *   - optional output register
 *   - 25 configuration bits
 *
 * It is a structural netlist of the custom leaf cells in macros/cells (config
 * bits merged with the multiplexers they drive) and a few PDK cells. Instance
 * names are referenced by the placement in macros/clb/gen_floorplan.py.
 *
 * LUT input j picks one of four sources with isel[2j+1:2j]:
 *   0: u[2j]   1: u[2j+1]   2: c[j]   3: own register (j = 0) or r[j-1]
 *
 * Config is written in three words, each while row_n and its word_n are low:
 *   word_n[0]:             d = {lut[11:8],  lut[3:0]}
 *   word_n[1]: d8 = ff_en, d = {lut[15:12], lut[7:4]}
 *   word_n[2]:             u[2j] = isel[2j+1], u[2j+1] = isel[2j]
 * lut[idx] is the output for {in3,in2,in1,in0} = idx; ff_en = 1 registers it.
 * d, d8 and u must be stable from before word_n falls until after it rises.
 */

`default_nettype none

module tlablab_ufpga_clb (
    input  wire       clk,     // user clock (stopped while configuring)
    input  wire       rst_n,
    input  wire       row_n,   // config: CLB select
    input  wire [2:0] word_n,  // config: word strobes
    input  wire [7:0] d,       // config data
    input  wire       d8,
    input  wire [7:0] u,       // fabric inputs, and config data of word 2
    input  wire [3:0] c,       // source 2 of LUT input j
    input  wire [2:0] r,       // source 3 of LUT input j+1
    output wire       out,     // LUT or register, per ff_en
    output wire       q        // always the register
);

  wire [2:0] wl, wlb_a, wlb_b;    // config word lines, complements made twice
  wire [3:0] in, in_b;            // LUT inputs
  wire       in0_bl, in1_bl;      // local complements for u_lut_lo
  wire [3:0] quarter;             // LUT quarters, inverted
  wire       lut_out;

`ifdef SYNTHESIS
  sg13cmos5l_nor2_1 u_wl0 (.Y(wl[0]), .A(row_n), .B(word_n[0]));
  sg13cmos5l_nor2_1 u_wl1 (.Y(wl[1]), .A(row_n), .B(word_n[1]));
  sg13cmos5l_nor2_1 u_wl2 (.Y(wl[2]), .A(row_n), .B(word_n[2]));
  sg13cmos5l_inv_1 u_wlb0a (.Y(wlb_a[0]), .A(wl[0]));
  sg13cmos5l_inv_1 u_wlb1a (.Y(wlb_a[1]), .A(wl[1]));
  sg13cmos5l_inv_1 u_wlb2a (.Y(wlb_a[2]), .A(wl[2]));
  sg13cmos5l_inv_1 u_wlb0b (.Y(wlb_b[0]), .A(wl[0]));
  sg13cmos5l_inv_1 u_wlb1b (.Y(wlb_b[1]), .A(wl[1]));
  sg13cmos5l_inv_1 u_wlb2b (.Y(wlb_b[2]), .A(wl[2]));
  sg13cmos5l_inv_1 u_in0b (.Y(in0_bl), .A(in[0]));
  sg13cmos5l_inv_1 u_in1b (.Y(in1_bl), .A(in[1]));
  sg13cmos5l_dfrbpq_1 u_ff (.Q(q), .D(lut_out), .CLK(clk), .RESET_B(rst_n));
`else
  assign wl     = ~({3{row_n}} | word_n);
  assign wlb_a  = ~wl;
  assign wlb_b  = ~wl;
  assign in0_bl = ~in[0];
  assign in1_bl = ~in[1];
  reg q_r;
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) q_r <= 1'b0;
    else        q_r <= lut_out;
  assign q = q_r;
`endif

  // Input multiplexers
  tlablab_ufpga_imux4 u_imux0 (.Y(in[0]), .YB(in_b[0]), .A0(u[0]), .A1(u[1]), .A2(c[0]), .A3(q),    .WL(wl[2]), .WLB(wlb_a[2]));
  tlablab_ufpga_imux4 u_imux1 (.Y(in[1]), .YB(in_b[1]), .A0(u[2]), .A1(u[3]), .A2(c[1]), .A3(r[0]), .WL(wl[2]), .WLB(wlb_a[2]));
  tlablab_ufpga_imux4 u_imux2 (.Y(in[2]), .YB(in_b[2]), .A0(u[4]), .A1(u[5]), .A2(c[2]), .A3(r[1]), .WL(wl[2]), .WLB(wlb_b[2]));
  tlablab_ufpga_imux4 u_imux3 (.Y(in[3]), .YB(in_b[3]), .A0(u[6]), .A1(u[7]), .A2(c[3]), .A3(r[2]), .WL(wl[2]), .WLB(wlb_a[2]));

  // LUT: in[1:0] picks a bit in every quarter, in[3:2] picks the quarter. in[1] drives S0 and in[0] S1 (straight wires
  // between the cells), so BL1 and BL2 are swapped to keep the bits of d in the order of the LUT index
  tlablab_ufpga_lut8 u_lut_lo (.O0(quarter[1]), .O1(quarter[0]), .BL0(d[0]), .BL1(d[2]), .BL2(d[1]), .BL3(d[3]),
                               .WL0(wl[1]), .WLB0(wlb_b[1]), .WL1(wl[0]), .WLB1(wlb_b[0]),
                               .S0(in[1]), .S0B(in1_bl), .S1(in[0]), .S1B(in0_bl));
  tlablab_ufpga_lut8 u_lut_hi (.O0(quarter[3]), .O1(quarter[2]), .BL0(d[4]), .BL1(d[6]), .BL2(d[5]), .BL3(d[7]),
                               .WL0(wl[1]), .WLB0(wlb_a[1]), .WL1(wl[0]), .WLB1(wlb_a[0]),
                               .S0(in[1]), .S0B(in_b[1]), .S1(in[0]), .S1B(in_b[0]));
  // S0 is driven by the inverted in[2] (straight wires between the cells), so the data inputs are swapped in pairs
  tlablab_ufpga_mux4i u_lutmux (.Y(lut_out), .A1(quarter[0]), .A0(quarter[1]), .A3(quarter[2]), .A2(quarter[3]),
                                .S0(in_b[2]), .S0B(in[2]), .S1(in[3]), .S1B(in_b[3]));

  // Output: LUT or register
  tlablab_ufpga_omux2 u_omux (.X(out), .A0(lut_out), .A1(q), .BL(d8), .WL(wl[1]), .WLB(wlb_b[1]));

endmodule
