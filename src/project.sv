/*
 * Copyright (c) 2026 Samuel Darrall
 * SPDX-License-Identifier: Apache-2.0
 *
 * uFPGA: a micro FPGA fabric for a single Tiny Tapeout tile.
 *
 * Base version: a row of N_CLB LUT4 CLBs on one serial configuration chain.
 *
 * Pins
 *   ui_in[7:0]   fabric inputs
 *   uo_out[7:0]  fabric outputs (uo_out[i] = CLB i output)
 *   uio_in[0]    cfg_en   - 1: shift config chain (user registers hold)
 *   uio_in[1]    cfg_data - config bit shifted in on each clk rising edge
 *   uio_out[2]   cfg_out  - end of the config chain (for readback / verify)
 *
 * Loading: hold cfg_en high and shift the whole bitstream MSB-first.
 * The bitstream is {CLB[N-1].cfg, ..., CLB[1].cfg, CLB[0].cfg}.
 *
 * Routing (placeholder - to be replaced by real switch boxes / connection
 * blocks): CLB i gets
 *   in[0] = ui_in[i]
 *   in[1] = ui_in[i+1]
 *   in[2] = ui_in[i+2]
 *   in[3] = registered output (q) of CLB i-1  (ring, wraps around)
 * Feedback only ever goes through a register, so the fabric has no
 * structural combinational loops.
 */

`default_nettype none

module tt_um_tlablab_ufpga (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

  localparam int N_CLB = 8;
  localparam int K     = 4;

  // ---------------------------------------------------------------------------
  // Pin mapping
  // ---------------------------------------------------------------------------
  logic cfg_en, cfg_data, cfg_out;

  assign cfg_en   = uio_in[0];
  assign cfg_data = uio_in[1];

  assign uio_out = {5'b0, cfg_out, 2'b0};
  assign uio_oe  = 8'b0000_0100;

  // ---------------------------------------------------------------------------
  // Fabric
  // ---------------------------------------------------------------------------
  logic [N_CLB:0]   chain;
  logic [N_CLB-1:0] clb_out;
  logic [N_CLB-1:0] clb_q;

  assign chain[0] = cfg_data;
  assign cfg_out  = chain[N_CLB];

  for (genvar i = 0; i < N_CLB; i++) begin : g_clb
    fpga_clb #(
        .K(K)
    ) u_clb (
        .clk    (clk),
        .rst_n  (rst_n),
        .cfg_en (cfg_en),
        .cfg_in (chain[i]),
        .cfg_out(chain[i+1]),
        .in     ({clb_q[(i+N_CLB-1)%N_CLB], ui_in[(i+2)%8], ui_in[(i+1)%8], ui_in[i%8]}),
        .out    (clb_out[i]),
        .q      (clb_q[i])
    );
  end

  assign uo_out = clb_out;

  // List all unused inputs to prevent warnings
  wire _unused = &{ena, uio_in[7:2], 1'b0};

endmodule
