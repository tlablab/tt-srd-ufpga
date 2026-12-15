/*
 * Copyright (c) 2026 Samuel Darrall
 * SPDX-License-Identifier: Apache-2.0
 *
 * tlablab_ufpga_tile: four uFPGA CLBs, hardened as one macro (macros/tile/).
 *
 * The name is prefixed so it cannot clash with cells from other projects on
 * the shuttle.
 *
 * The tile holds CLBs k..k+3 of the fabric (k = 4 * tile number); CLB k+L is
 * local CLB L. Its routing is described relative to k, so every tile is the
 * same macro and the top level wires the ports up per tile:
 *
 *   u[i]   = ui_in[(k + i) % 8]
 *   qx[m]  = q of CLB (k-1-m) mod 12, the registers of the previous tile
 *
 * LUT input j of CLB n (n = k + L) picks one of four sources:
 *
 *   0: ui_in[(n + j) % 8]
 *   1: ui_in[(n + j + 4) % 8]
 *   2: out of CLB n-1-j if it is in this tile (combinational if that CLB is),
 *      otherwise q of CLB (n-1-j) mod 12
 *   3: q of CLB (n - j) mod 12 (registered; j = 0 is the CLB's own register)
 *
 * Combinational paths stay inside a tile and only run from lower to higher
 * CLBs, so no configuration makes a combinational loop, and the longest
 * combinational path is 4 CLBs: every configuration meets timing at 50 MHz.
 */

`default_nettype none

module tlablab_ufpga_tile (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        hold,
    input  wire        cfg_clr_n,
    input  wire [ 3:0] cfg_we,  // one per CLB
    input  wire [24:0] cfg_d,   // config frame, shared by the four CLBs
    input  wire [ 7:0] u,
    input  wire [ 3:0] qx,
    output wire [ 3:0] out,
    output wire [ 3:0] q
);

  for (genvar l = 0; l < 4; l++) begin : g_clb
    wire [15:0] cand;

    for (genvar j = 0; j < 4; j++) begin : g_in
      assign cand[4*j+0] = u[(l+j)%8];
      assign cand[4*j+1] = u[(l+j+4)%8];

      if (l - 1 - j >= 0) begin : g_comb_local
        assign cand[4*j+2] = out[l-1-j];
      end else begin : g_comb_ext
        assign cand[4*j+2] = qx[j-l];
      end

      if (l - j >= 0) begin : g_reg_local
        assign cand[4*j+3] = q[l-j];
      end else begin : g_reg_ext
        assign cand[4*j+3] = qx[j-l-1];
      end
    end

    tlablab_ufpga_clb u_clb (
        .clk      (clk),
        .rst_n    (rst_n),
        .hold     (hold),
        .cfg_clr_n(cfg_clr_n),
        .cfg_we   (cfg_we[l]),
        .cfg_d    (cfg_d),
        .cand     (cand),
        .out      (out[l]),
        .q        (q[l])
    );
  end

endmodule
