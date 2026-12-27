/*
 * Copyright (c) 2026 Samuel Darrall
 * SPDX-License-Identifier: Apache-2.0
 *
 * tlablab_ufpga_clb: one uFPGA configurable logic block.
 *
 *   - 4:1 input multiplexer on each of the 4 LUT inputs
 *   - 4-input LUT
 *   - optional output register
 *   - 25 configuration bits
 */

`default_nettype none

module tlablab_ufpga_clb (
    input  wire            clk,
    input  wire            rst_n,
    input  wire        clr,    // config: clear all bits
    input  wire [2:0]  wl,     // config: write lut[7:0], lut[15:8], isel
    input  wire [7:0]  d,      // config data
    input  wire        ff_en,  // config bit kept by the group: out is the register
    input  wire [15:0] src,    // sources of LUT input j in bits 4j+3..4j
    output wire        out,    // LUT or register
    output wire        q       // always the register
);

  wire        clr_b;
  wire [15:0] lut;
  wire [7:0]  isel;
  wire [3:0]  in;
  wire        lut_out;

  tlablab_ufpga_buf #(.STRENGTH(2)) u_clr_b (.a(clr), .x(clr_b));

  for (genvar b = 0; b < 8; b++) begin : g_cfg
    tlablab_ufpga_cfg u_lo   (.clr(clr_b), .wl(wl[0]), .d(d[b]), .q(lut[b]));
    tlablab_ufpga_cfg u_hi   (.clr(clr_b), .wl(wl[1]), .d(d[b]), .q(lut[8+b]));
    tlablab_ufpga_cfg u_isel (.clr(clr_b), .wl(wl[2]), .d(d[b]), .q(isel[b]));
  end

  for (genvar j = 0; j < 4; j++) begin : g_in
    tlablab_ufpga_mux #(.L(1)) u_imux (.a(src[4*j+:4]), .s(isel[2*j+:2]), .y(in[j]));
  end

  tlablab_ufpga_mux #(.L(2)) u_lut (.a(lut), .s(in), .y(lut_out));

  // The register takes the LUT's value also while ff_en = 0
`ifdef UFPGA_PDK_CELLS
  /* verilator lint_off PINMISSING */
  (* keep *) sg13cmos5l_dfrbpq_1 u_ff (.Q(q), .D(lut_out), .CLK(clk), .RESET_B(rst_n));
  (* keep *) sg13cmos5l_mux2_1 u_omux (.X(out), .A0(lut_out), .A1(q), .S(ff_en));
  /* verilator lint_on PINMISSING */
`else
  reg q_r;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) q_r <= 1'b0;
    else        q_r <= lut_out;
  end
  assign q   = q_r;
  assign out = ff_en ? q_r : lut_out;
`endif

endmodule
