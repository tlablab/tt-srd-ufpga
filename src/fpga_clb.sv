/*
 * Copyright (c) 2026 Samuel Darrall
 * SPDX-License-Identifier: Apache-2.0
 *
 * fpga_clb: one configurable logic block.
 *
 *   - K-input LUT (truth table held in config bits)
 *   - optional output register (selected by a config bit)
 *   - its own slice of the global configuration shift chain
 *
 * Config layout (CFG_BITS = 2**K + 1):
 *   cfg[2**K]       ff_en : 1 = output is registered, 0 = output is combinational
 *   cfg[2**K-1:0]   lut   : lut[idx] is the output when in == idx
 *
 * Shifting: while cfg_en is high, bits enter at cfg[0] and leave from
 * cfg[CFG_BITS-1] (cfg_out), so CLBs can be daisy-chained.
 */

`default_nettype none

module fpga_clb #(
    parameter int K = 4
) (
    input  logic         clk,
    input  logic         rst_n,

    // Configuration chain
    input  logic         cfg_en,
    input  logic         cfg_in,
    output logic         cfg_out,

    // Fabric
    input  logic [K-1:0] in,
    output logic         out,  // LUT or register, per ff_en
    output logic         q     // always the register (loop-free feedback path)
);

  localparam int LUT_BITS = 1 << K;
  localparam int CFG_BITS = LUT_BITS + 1;

  // ---------------------------------------------------------------------------
  // Configuration storage (no reset: contents are undefined until loaded)
  // ---------------------------------------------------------------------------
  logic [CFG_BITS-1:0] cfg;

  always_ff @(posedge clk) begin
    if (cfg_en) cfg <= {cfg[CFG_BITS-2:0], cfg_in};
  end

  assign cfg_out = cfg[CFG_BITS-1];

  logic                ff_en;
  logic [LUT_BITS-1:0] lut;
  assign {ff_en, lut} = cfg;

  // ---------------------------------------------------------------------------
  // Logic
  // ---------------------------------------------------------------------------
  logic lut_out;
  assign lut_out = lut[in];

  // User register is frozen while the fabric is being configured.
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)       q <= 1'b0;
    else if (!cfg_en) q <= lut_out;
  end

  assign out = ff_en ? q : lut_out;

endmodule
