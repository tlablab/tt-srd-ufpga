/*
 * Copyright (c) 2026 Samuel Darrall
 * SPDX-License-Identifier: Apache-2.0
 *
 * tlablab_ufpga_array: 57 CLBs (tlablab_ufpga_clb, one macro each) in 3
 * columns of 19 rows, and the wires between them. No other cells.
 *
 * CLB n is in column n / 19, row n % 19. Column 0 is the right one, close to
 * the pins of the outputs it drives; row 0 is at the bottom. The wiring is
 * drawn by macros/array/gen_array.py, which finds CLBs by instance name.
 */

`default_nettype none

module tlablab_ufpga_array (
`ifdef USE_POWER_PINS
    inout  wire        VPWR,
    inout  wire        VGND,
`endif
    input  wire        clk,
    input  wire        rst_n,
    input  wire [7:0]  ui,      // fabric inputs, and config data
    input  wire [2:0]  ui_r,    // ui[3], ui[1], ui[0] again: config data lines at the right edge
    input  wire        ff_en,   // config data: 9th bit of word 1
    input  wire [18:0] row_n,   // config: row select
    input  wire [8:0]  word_n,  // config: write strobes, 3 per column
    output wire [15:0] po       // fabric outputs
);

  localparam int N_COL = 3;
  localparam int N_ROW = 19;
  localparam int N_CLB = N_COL * N_ROW;

  wire [N_CLB-1:0] out;
  wire [N_CLB-1:0] q;

  for (genvar n = 0; n < N_CLB; n++) begin : g_clb
    localparam int COL = n / N_ROW;
    localparam int ROW = n % N_ROW;

    wire [7:0] d = (COL == 0) ? {ui[7:4], ui_r[2], ui[2], ui_r[1:0]} : ui;
    wire [3:0] prev;    // source 2 of LUT input j
    wire [2:0] prev_q;  // source 3 of LUT input j+1

    for (genvar j = 0; j < 4; j++) begin : g_prev
      localparam int M = (n - 1 - j + N_CLB) % N_CLB;
      if (n % 4 > j) assign prev[j] = out[M];
      else           assign prev[j] = q[M];
      if (j < 3) assign prev_q[j] = q[M];
    end

    tlablab_ufpga_clb u_clb (
`ifdef USE_POWER_PINS
        .VPWR(VPWR), .VGND(VGND),
`endif
        .clk(clk), .rst_n(rst_n),
        .row_n(row_n[ROW]), .word_n(word_n[3*COL+:3]),
        .d(d), .d8(ff_en), .u(ui),
        .c(prev), .r(prev_q),
        .out(out[n]), .q(q[n])
    );
  end

  // The last CLB of every group of four, and both outputs of the last CLB
  for (genvar g = 0; g < 14; g++) begin : g_out
    assign po[g] = out[4*g+3];
  end
  assign po[14] = out[N_CLB-1];
  assign po[15] = q[N_CLB-1];

endmodule
