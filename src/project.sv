/*
 * Copyright (c) 2026 Samuel Darrall
 * SPDX-License-Identifier: Apache-2.0
 *
 * uFPGA: a micro FPGA fabric for a single Tiny Tapeout tile.
 *
 * Twelve LUT4 CLBs with programmable inputs, in three tile macros of four
 * (tlablab_ufpga_tile, see that file for the routing). Each CLB keeps its 25
 * configuration bits in latches, written one frame (one CLB) at a time from a
 * 25-bit frame shift register.
 *
 * Pins
 *   ui_in[7:0]   fabric inputs
 *   uo_out[7:0]  fabric outputs: uo_out[i] = out of CLB i, or of CLB i+4 if
 *                output select bit i is set
 *   uio_in[0]    CFG_EN    - 1: configuration mode (user registers hold)
 *   uio_in[1]    CFG_DATA  - frame bit, shifted in on each clk rising edge
 *   uio_out[2]   CFG_OUT   - last bit of the frame register (scan out)
 *   uio_in[3]    CFG_WE    - write the frame register to frame CFG_ADDR
 *   uio_in[7:4]  CFG_ADDR  - frame to write: 0-11 = CLB, 12 = output select
 *                            (frame bits 7:0), 13-14 = ignored, 15 = clear
 *
 * Loading one frame (CFG_EN held high throughout):
 *   1. 25 clocks with CFG_WE=0: shift the frame in MSB first.
 *   2. 1 clock with CFG_WE=1 and CFG_ADDR set: the frame is written.
 *   3. 1 idle clock with CFG_WE=0: shifting is ignored on this clock so the
 *      latches close before the frame register changes.
 *
 * Clearing: a write to address 15 (CFG_EN=1, CFG_WE=1, CFG_ADDR=15 for one
 * clock) clears every configuration bit: all LUTs output 0, all inputs and
 * outputs select source 0. The configuration is undefined at power-up.
 */

`default_nettype none

module tt_um_tlablab_ufpga (
`ifdef USE_POWER_PINS
    // Defined only by LibreLane, to connect the tile macros' power pins
    inout  wire       VPWR,
    inout  wire       VGND,
`endif
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

  localparam int N_CLB    = 12;
  localparam int N_FRAME  = N_CLB + 1;  // CLBs + output select
  localparam int CFG_BITS = 25;

  // ---------------------------------------------------------------------------
  // Pin mapping
  // ---------------------------------------------------------------------------
  logic       cfg_en, cfg_data, cfg_we;
  logic [3:0] cfg_addr;

  assign cfg_en   = uio_in[0];
  assign cfg_data = uio_in[1];
  assign cfg_we   = uio_in[3];
  assign cfg_addr = uio_in[7:4];

  logic [CFG_BITS-1:0] frame;

  assign uio_out = {5'b0, frame[CFG_BITS-1], 2'b0};
  assign uio_oe  = 8'b0000_0100;

  // ---------------------------------------------------------------------------
  // Configuration: frame register, write strobes, clear
  // ---------------------------------------------------------------------------
  // One flip-flop per frame drives its latch enable, so the enable cannot glitch.
  logic [N_FRAME-1:0] we_q;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) we_q <= '0;
    else        we_q <= (cfg_en && cfg_we) ? N_FRAME'(1) << cfg_addr : '0;
  end

  // No shifting while a write is being issued or while a latch is still open,
  // so the frame is stable until well after the latch enable has fallen.
  logic shift;
  assign shift = cfg_en && !cfg_we && !(|we_q);

  always_ff @(posedge clk) begin
    if (shift) frame <= {frame[CFG_BITS-2:0], cfg_data};
  end

  // Configuration clear (write to address 15), from a flip-flop so it cannot
  // glitch either
  logic cfg_clr_n;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) cfg_clr_n <= 1'b1;
    else        cfg_clr_n <= !(cfg_en && cfg_we && cfg_addr == 4'd15);
  end

  // ---------------------------------------------------------------------------
  // Fabric: tile macros (instance names are referenced by src/config.json)
  // ---------------------------------------------------------------------------
  logic [N_CLB-1:0] clb_out;
  logic [N_CLB-1:0] clb_q;

  // Per-tile routing ports, see tlablab_ufpga_tile.sv
  logic [23:0] u;   // 8 per tile
  logic [11:0] qx;  // 4 per tile: the registers of the previous tile

  for (genvar t = 0; t < 3; t++) begin : g_tile_wiring
    localparam int K = 4 * t;  // first CLB of this tile

    for (genvar i = 0; i < 8; i++) begin : g_u
      assign u[8*t+i] = ui_in[(K+i)%8];
    end

    for (genvar m = 0; m < 4; m++) begin : g_qx
      assign qx[4*t+m] = clb_q[(K-1-m+N_CLB)%N_CLB];
    end
  end

  tlablab_ufpga_tile tile_0 (
`ifdef USE_POWER_PINS
      .VPWR(VPWR), .VGND(VGND),
`endif
      .clk(clk), .rst_n(rst_n), .hold(cfg_en), .cfg_clr_n(cfg_clr_n),
      .cfg_we(we_q[3:0]), .cfg_d(frame),
      .u(u[7:0]), .qx(qx[3:0]),
      .out(clb_out[3:0]), .q(clb_q[3:0])
  );

  tlablab_ufpga_tile tile_1 (
`ifdef USE_POWER_PINS
      .VPWR(VPWR), .VGND(VGND),
`endif
      .clk(clk), .rst_n(rst_n), .hold(cfg_en), .cfg_clr_n(cfg_clr_n),
      .cfg_we(we_q[7:4]), .cfg_d(frame),
      .u(u[15:8]), .qx(qx[7:4]),
      .out(clb_out[7:4]), .q(clb_q[7:4])
  );

  tlablab_ufpga_tile tile_2 (
`ifdef USE_POWER_PINS
      .VPWR(VPWR), .VGND(VGND),
`endif
      .clk(clk), .rst_n(rst_n), .hold(cfg_en), .cfg_clr_n(cfg_clr_n),
      .cfg_we(we_q[11:8]), .cfg_d(frame),
      .u(u[23:16]), .qx(qx[11:8]),
      .out(clb_out[11:8]), .q(clb_q[11:8])
  );

  // ---------------------------------------------------------------------------
  // Output select (frame 12, bits 7:0)
  // ---------------------------------------------------------------------------
  logic [7:0] osel;

  always_latch begin
    if (!cfg_clr_n)       osel = '0;
    else if (we_q[N_CLB]) osel = frame[7:0];
  end

  for (genvar i = 0; i < 8; i++) begin : g_uo
    assign uo_out[i] = osel[i] ? clb_out[i+4] : clb_out[i];
  end

  // List all unused inputs to prevent warnings
  wire _unused = &{ena, uio_in[2], frame[CFG_BITS-1:8], 1'b0};

endmodule
