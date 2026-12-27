/*
 * Copyright (c) 2026 Samuel Darrall
 * SPDX-License-Identifier: Apache-2.0
 *
 * tlablab_ufpga_group: a cluster of four CLBs, and the four lines that bring in
 * signals from outside. Hardened as a macro, see macros/group. Each line carries any input pin or any export: every
 * group exports out of its CLBs 3 and 1.
 *
 * LUT input j of CLB n picks with isel[2j+1:2j]:
 *   0: q of CLB n-j (j = 0 is the CLB's own register)
 *   1: out of CLB n-1-j if it is in this group, otherwise its q
 *   2: line (j+1) mod 4
 *   3: line j
 * So nothing listens to the lines after a clear, see src/project.sv.
 * Line l picks with lsel[l]:
 *   0-7: ui[lsel]    8-15: ex[lsel-8]    16-31: ex[8 + lsel[0]]
 *
 * Config, 15 words of 8 bits:
 *   3c, 3c+1, 3c+2 for CLB c = 0-3: lut[7:0], lut[15:8], isel[7:0]
 *   12-14: bytes 0-2 of {ff_en[3], lsel[3], ..., ff_en[0], lsel[0]}
 */

`default_nettype none

module tlablab_ufpga_group (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        clr,      // config: clear all bits
    input  wire        group_n,  // config: low writes the word that word_n selects
    input  wire [14:0] word_n,
    input  wire [7:0]  d,        // config data
    input  wire [7:0]  ui,
    input  wire [9:0]  ex,       // out of CLBs 4g+3 (bit g) and 4g+1 (bit 5+g) of all groups
    input  wire [3:0]  q_below,  // q of the group before
    output wire [3:0]  out,
    output wire [3:0]  q
);

  wire        clr_b;
  wire [14:0] wl;
  wire [23:0] cfg;
  wire [3:0]  line;

  tlablab_ufpga_buf #(.STRENGTH(2)) u_clr_b (.a(clr), .x(clr_b));
  for (genvar w = 0; w < 15; w++) begin : g_wl
`ifdef UFPGA_PDK_CELLS
    /* verilator lint_off PINMISSING */
    (* keep *) sg13cmos5l_nor2_1 u_wl (.Y(wl[w]), .A(group_n), .B(word_n[w]));
    /* verilator lint_on PINMISSING */
`else
    assign wl[w] = ~(group_n | word_n[w]);
`endif
  end

  for (genvar b = 0; b < 24; b++) begin : g_cfg
    tlablab_ufpga_cfg u_bit (.clr(clr_b), .wl(wl[12+b/8]), .d(d[b%8]), .q(cfg[b]));
  end

  for (genvar l = 0; l < 4; l++) begin : g_line
    wire [4:0] s = cfg[6*l+:5];
    wire low, high;
    tlablab_ufpga_mux #(.L(2)) u_low (.a({ex[7:0], ui}), .s(s[3:0]), .y(low));
`ifdef UFPGA_PDK_CELLS
    /* verilator lint_off PINMISSING */
    (* keep *) sg13cmos5l_mux2_1 u_high (.X(high), .A0(ex[8]), .A1(ex[9]), .S(s[0]));
    (* keep *) sg13cmos5l_mux2_2 u_line (.X(line[l]), .A0(low), .A1(high), .S(s[4]));
    /* verilator lint_on PINMISSING */
`else
    assign high    = s[0] ? ex[9] : ex[8];
    assign line[l] = s[4] ? high : low;
`endif
  end

  // The CLBs that a CLB of this group can see: the group before, then this one
  wire [7:0] q_all = {q, q_below};
  wire [7:0] near  = {out, q_below};

  for (genvar c = 0; c < 4; c++) begin : g_clb
    wire [15:0] src;
    for (genvar j = 0; j < 4; j++) begin : g_src
      assign src[4*j+:4] = {line[j], line[(j+1)%4], near[3+c-j], q_all[4+c-j]};
    end
    tlablab_ufpga_clb u_clb (
        .clk(clk), .rst_n(rst_n), .clr(clr), .wl(wl[3*c+:3]), .d(d), .ff_en(cfg[6*c+5]),
        .src(src), .out(out[c]), .q(q[c])
    );
  end

endmodule
