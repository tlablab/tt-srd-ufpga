/*
 * Copyright (c) 2026 Samuel Darrall
 * SPDX-License-Identifier: Apache-2.0
 *
 * tlablab_ufpga_clb: one uFPGA configurable logic block.
 *
 *   - 4:1 input multiplexer on each of the 4 LUT inputs
 *   - 4-input LUT
 *   - optional output register
 *   - 25 configuration bits held in latches
 *
 * The 9 multiplexers are PDK mux4 cells (tlablab_ufpga_mux4).
 *
 * Four of these make up one tile macro (tlablab_ufpga_tile).
 *
 * Config frame layout (25 bits):
 *   cfg[24:17]  isel  : isel[2j+1:2j] picks the source of LUT input j
 *   cfg[16]     ff_en : 1 = output is registered, 0 = output is combinational
 *   cfg[15:0]   lut   : lut[idx] is the output when {in3, in2, in1, in0} == idx
 *
 * The latches are transparent while cfg_we is high and cleared while cfg_clr_n
 * is low. Both must come straight from flip-flops (no glitches), and cfg_d must
 * be stable while cfg_we is high and for a while after it falls: the top level
 * guarantees all three.
 */

`default_nettype none

module tlablab_ufpga_clb (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        hold,       // 1 = user register keeps its value (configuring)
    input  wire        cfg_clr_n,  // 0 = clear the configuration
    input  wire        cfg_we,     // config latch enable
    input  wire [24:0] cfg_d,      // config frame
    input  wire [15:0] cand,       // cand[4*j + c]: source c for LUT input j
    output wire        out,        // LUT or register, per ff_en
    output reg         q           // always the register
);

  // ---------------------------------------------------------------------------
  // Configuration latches
  // ---------------------------------------------------------------------------
  logic [24:0] cfg;

  always_latch begin
    if (!cfg_clr_n)  cfg = '0;
    else if (cfg_we) cfg = cfg_d;
  end

  logic [ 7:0] isel;
  logic        ff_en;
  logic [15:0] lut;
  assign {isel, ff_en, lut} = cfg;

  // ---------------------------------------------------------------------------
  // Input multiplexers
  // ---------------------------------------------------------------------------
  logic [3:0] in;

  for (genvar j = 0; j < 4; j++) begin : g_in
    tlablab_ufpga_mux4 u_mux (
        .a(cand[4*j+:4]),
        .s(isel[2*j+:2]),
        .x(in[j])
    );
  end

  // ---------------------------------------------------------------------------
  // LUT (two levels of 4:1 multiplexers) and register
  // ---------------------------------------------------------------------------
  logic [3:0] lut_l1;

  for (genvar m = 0; m < 4; m++) begin : g_lut
    tlablab_ufpga_mux4 u_mux (
        .a(lut[4*m+:4]),
        .s(in[1:0]),
        .x(lut_l1[m])
    );
  end

  logic lut_out;

  tlablab_ufpga_mux4 u_lut_mux (
      .a(lut_l1),
      .s(in[3:2]),
      .x(lut_out)
  );

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)     q <= 1'b0;
    else if (!hold) q <= lut_out;
  end

  assign out = ff_en ? q : lut_out;

endmodule
