/*
 * Copyright (c) 2026 Samuel Darrall
 * SPDX-License-Identifier: Apache-2.0
 *
 * tlablab_ufpga_clb: one uFPGA configurable logic block.
 *
 * Hardened on its own as a macro (see macros/clb/) and placed in a grid by the
 * top level. The name is prefixed so it cannot clash with cells from other
 * projects on the shuttle.
 *
 *   - 4-input LUT
 *   - optional output register
 *   - 17 configuration bits held in latches (about half the area of flip-flops)
 *
 * Config frame layout (17 bits):
 *   cfg[16]     ff_en : 1 = output is registered, 0 = output is combinational
 *   cfg[15:0]   lut   : lut[idx] is the output when in == idx
 *
 * The latches are transparent while cfg_we is high. cfg_we must come straight
 * from a flip-flop (no glitches), and cfg_d must be stable while it is high and
 * for a while after it falls: the top level guarantees both.
 */

`default_nettype none

module tlablab_ufpga_clb (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        hold,    // 1 = user register keeps its value (configuring)
    input  wire        cfg_we,  // config latch enable
    input  wire [16:0] cfg_d,   // config frame
    input  wire [ 3:0] in,
    output wire        out,     // LUT or register, per ff_en
    output reg         q        // always the register (loop-free feedback path)
);

  // ---------------------------------------------------------------------------
  // Configuration latches (no reset: contents are undefined until written)
  // ---------------------------------------------------------------------------
  logic [16:0] cfg;

  always_latch begin
    if (cfg_we) cfg = cfg_d;
  end

  logic        ff_en;
  logic [15:0] lut;
  assign {ff_en, lut} = cfg;

  // ---------------------------------------------------------------------------
  // Logic
  // ---------------------------------------------------------------------------
  logic lut_out;
  assign lut_out = lut[in];

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)     q <= 1'b0;
    else if (!hold) q <= lut_out;
  end

  assign out = ff_en ? q : lut_out;

endmodule
