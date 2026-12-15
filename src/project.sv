/*
 * Copyright (c) 2026 Samuel Darrall
 * SPDX-License-Identifier: Apache-2.0
 *
 * uFPGA: a micro FPGA fabric for a single Tiny Tapeout tile.
 *
 * Eight LUT4 CLBs (tlablab_ufpga_clb, a hard macro placed in a 4x2 grid).
 * Each CLB keeps its 17 configuration bits in latches, written one frame
 * (one CLB) at a time from a 17-bit frame shift register.
 *
 * Pins
 *   ui_in[7:0]   fabric inputs
 *   uo_out[7:0]  fabric outputs (uo_out[i] = CLB i output)
 *   uio_in[0]    CFG_EN    - 1: configuration mode (user registers hold)
 *   uio_in[1]    CFG_DATA  - frame bit, shifted in on each clk rising edge
 *   uio_out[2]   CFG_OUT   - last bit of the frame register (scan out)
 *   uio_in[3]    CFG_WE    - write the frame register into CLB CFG_ADDR
 *   uio_in[6:4]  CFG_ADDR  - CLB to write
 *
 * Loading one CLB (CFG_EN held high throughout):
 *   1. 17 clocks with CFG_WE=0: shift the frame in MSB first
 *      ({ff_en, lut[15:0]}).
 *   2. 1 clock with CFG_WE=1 and CFG_ADDR set: the frame is written.
 *   3. 1 idle clock with CFG_WE=0: shifting is ignored on this clock so the
 *      latches close before the frame register changes.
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
`ifdef USE_POWER_PINS
    // Defined only by LibreLane, to connect the CLB macros' power pins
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

  localparam int N_CLB    = 8;
  localparam int CFG_BITS = 17;

  // ---------------------------------------------------------------------------
  // Pin mapping
  // ---------------------------------------------------------------------------
  logic       cfg_en, cfg_data, cfg_we;
  logic [2:0] cfg_addr;

  assign cfg_en   = uio_in[0];
  assign cfg_data = uio_in[1];
  assign cfg_we   = uio_in[3];
  assign cfg_addr = uio_in[6:4];

  logic [CFG_BITS-1:0] frame;

  assign uio_out = {5'b0, frame[CFG_BITS-1], 2'b0};
  assign uio_oe  = 8'b0000_0100;

  // Configuration
  logic [N_CLB-1:0] we_q;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) we_q <= '0;
    else        we_q <= (cfg_en && cfg_we) ? N_CLB'(1) << cfg_addr : '0;
  end

  logic shift;
  assign shift = cfg_en && !cfg_we && !(|we_q);

  always_ff @(posedge clk) begin
    if (shift) frame <= {frame[CFG_BITS-2:0], cfg_data};
  end

  // Fabric: CLB macros
  logic [N_CLB-1:0] clb_out;
  logic [N_CLB-1:0] clb_q;

  tlablab_ufpga_clb clb_0 (
`ifdef USE_POWER_PINS
      .VPWR(VPWR), .VGND(VGND),
`endif
      .clk(clk), .rst_n(rst_n), .hold(cfg_en), .cfg_we(we_q[0]), .cfg_d(frame),
      .in ({clb_q[7], ui_in[2], ui_in[1], ui_in[0]}),
      .out(clb_out[0]), .q(clb_q[0])
  );

  tlablab_ufpga_clb clb_1 (
`ifdef USE_POWER_PINS
      .VPWR(VPWR), .VGND(VGND),
`endif
      .clk(clk), .rst_n(rst_n), .hold(cfg_en), .cfg_we(we_q[1]), .cfg_d(frame),
      .in ({clb_q[0], ui_in[3], ui_in[2], ui_in[1]}),
      .out(clb_out[1]), .q(clb_q[1])
  );

  tlablab_ufpga_clb clb_2 (
`ifdef USE_POWER_PINS
      .VPWR(VPWR), .VGND(VGND),
`endif
      .clk(clk), .rst_n(rst_n), .hold(cfg_en), .cfg_we(we_q[2]), .cfg_d(frame),
      .in ({clb_q[1], ui_in[4], ui_in[3], ui_in[2]}),
      .out(clb_out[2]), .q(clb_q[2])
  );

  tlablab_ufpga_clb clb_3 (
`ifdef USE_POWER_PINS
      .VPWR(VPWR), .VGND(VGND),
`endif
      .clk(clk), .rst_n(rst_n), .hold(cfg_en), .cfg_we(we_q[3]), .cfg_d(frame),
      .in ({clb_q[2], ui_in[5], ui_in[4], ui_in[3]}),
      .out(clb_out[3]), .q(clb_q[3])
  );

  tlablab_ufpga_clb clb_4 (
`ifdef USE_POWER_PINS
      .VPWR(VPWR), .VGND(VGND),
`endif
      .clk(clk), .rst_n(rst_n), .hold(cfg_en), .cfg_we(we_q[4]), .cfg_d(frame),
      .in ({clb_q[3], ui_in[6], ui_in[5], ui_in[4]}),
      .out(clb_out[4]), .q(clb_q[4])
  );

  tlablab_ufpga_clb clb_5 (
`ifdef USE_POWER_PINS
      .VPWR(VPWR), .VGND(VGND),
`endif
      .clk(clk), .rst_n(rst_n), .hold(cfg_en), .cfg_we(we_q[5]), .cfg_d(frame),
      .in ({clb_q[4], ui_in[7], ui_in[6], ui_in[5]}),
      .out(clb_out[5]), .q(clb_q[5])
  );

  tlablab_ufpga_clb clb_6 (
`ifdef USE_POWER_PINS
      .VPWR(VPWR), .VGND(VGND),
`endif
      .clk(clk), .rst_n(rst_n), .hold(cfg_en), .cfg_we(we_q[6]), .cfg_d(frame),
      .in ({clb_q[5], ui_in[0], ui_in[7], ui_in[6]}),
      .out(clb_out[6]), .q(clb_q[6])
  );

  tlablab_ufpga_clb clb_7 (
`ifdef USE_POWER_PINS
      .VPWR(VPWR), .VGND(VGND),
`endif
      .clk(clk), .rst_n(rst_n), .hold(cfg_en), .cfg_we(we_q[7]), .cfg_d(frame),
      .in ({clb_q[6], ui_in[1], ui_in[0], ui_in[7]}),
      .out(clb_out[7]), .q(clb_q[7])
  );

  assign uo_out = clb_out;

  // List all unused inputs to prevent warnings
  wire _unused = &{ena, uio_in[7], uio_in[2], 1'b0};

endmodule
