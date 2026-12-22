/*
 * Copyright (c) 2026 Samuel Darrall
 * SPDX-License-Identifier: Apache-2.0
 *
 * uFPGA: a micro FPGA fabric for a single Tiny Tapeout tile.
 *
 * 57 LUT4 CLBs with programmable inputs (tlablab_ufpga_clb, one hard macro per
 * CLB) in a 3 x 19 grid (tlablab_ufpga_array) that fills the tile, below one
 * row of standard cells with input buffers and the config address decoder.
 *
 * Fabric
 *   The CLBs form one chain, n = 0..56. LUT input j of CLB n picks one of:
 *     0: ui_in[2j]
 *     1: ui_in[2j+1]
 *     2: out of CLB n-1-j if it is in the same group of four (combinational if
 *        that CLB is), otherwise q of CLB (n-1-j) mod 57
 *     3: q of CLB (n-j) mod 57 (registered; j = 0 is the CLB's own register)
 *   Group g is CLBs 4g..4g+3, CLB 56 is alone. Combinational paths stay in a
 *   group and only run from lower to higher CLBs, so no configuration makes a
 *   combinational loop and the longest path is 4 CLBs.
 *
 * Pins, rst_n = 1 (run)
 *   ui_in[7:0]             fabric inputs
 *   {uio_out, uo_out}[g]   out of CLB 4g+3, the last one of group g (g = 0..13)
 *   uio_out[6]             out of CLB 56
 *   uio_out[7]             q of CLB 56
 *
 * Pins, rst_n = 0 (configure; the user registers are held at 0)
 *   uio_in[7:0]            address, uio is an input
 *   ui_in[7:0]             data
 *   clk = 1                writes the addressed config word
 *   Address and data must be stable from before clk rises until after it has
 *   fallen, and clk must be low when rst_n changes. A reset without writing is
 *   a low pulse on rst_n with clk low, or with address 0xFF.
 *
 * Address: {row[3:0],         word[1:0], col[1:0]} for rows 0-15 (col = 0-2) and
 *          {col[1:0], row-16, word[1:0], 2'b11}    for rows 16-18
 *   CLB n is in column n / 19, row n % 19.
 *   word 0: data = {lut[11:8],  lut[3:0]}
 *   word 1: data = {lut[15:12], lut[7:4]}, ff_en = 0
 *   word 3: data = {lut[15:12], lut[7:4]}, ff_en = 1
 *   word 2: data[2j] = source of LUT input j, bit 1; data[2j+1] = bit 0
 * The configuration is undefined at power-up.
 */

`default_nettype none

module tt_um_tlablab_ufpga (
`ifdef USE_POWER_PINS
    // Defined only by LibreLane, to connect the array's power pins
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

  localparam int N_COL = 3;
  localparam int N_ROW = 19;

  // ---------------------------------------------------------------------------
  // Buffers for the nets that go to every CLB, and the config address decoder
  // ---------------------------------------------------------------------------
  // One active-low line per row, and one per column and word. Only the word
  // lines carry the write pulse, and each of them is a single gate with inputs
  // that are stable while clk is high, so they are free of glitches.
  wire [7:0]       ui;         // fabric inputs, and config data
  wire             ff_en;      // config data: 9th bit of word 1
  wire             clb_clk;
  wire             clb_rst_n;
  wire [N_ROW-1:0] row_n;
  wire [8:0]       word_n;     // 3 per column

`ifndef SYNTHESIS
  assign ui        = ui_in;
  assign ff_en     = uio_in[3];
  assign clb_clk   = clk;
  assign clb_rst_n = rst_n;
  assign uio_oe    = {8{rst_n}};

  wire       top_rows = &uio_in[1:0];  // rows 16-18
  wire [1:0] col      = top_rows ? uio_in[7:6] : uio_in[1:0];
  wire [1:0] word     = uio_in[3:2];
  wire       write    = clk & ~rst_n;

  for (genvar r = 0; r < N_ROW; r++) begin : g_row
    if (r < 16) assign row_n[r] = ~(~top_rows & (uio_in[7:4] == 4'(r)));
    else        assign row_n[r] = ~(top_rows & (uio_in[5:4] == 2'(r)));
  end

  for (genvar c = 0; c < N_COL; c++) begin : g_col
    assign word_n[3*c+0] = ~(write & (col == 2'(c)) & (word == 2'd0));
    assign word_n[3*c+1] = ~(write & (col == 2'(c)) & word[0]);
    assign word_n[3*c+2] = ~(write & (col == 2'(c)) & (word == 2'd2));
  end
`else
  // The same in cells of the one row above the CLBs: mapped by hand to fit, and
  // placed by macros/array/place_glue.py
  wire [7:0] a = {uio_in[1:0], uio_in[3:2], uio_in[7:4]};  // {col, word, row}
  wire       a2_n, a3_n, a6_n, a7_n;
  wire       top;             // rows 16-18
  wire [3:0] lo;              // a[1:0] == n
  wire [3:0] hi;              // a[3:2] == n, rows 0-15
  wire [2:0] top_col_n;       // a[3:2] == n, rows 16-18
  wire [2:0] col;
  wire       word0, word2, write;

  for (genvar i = 0; i < 8; i++) begin : g_buf
    (* keep *) sg13cmos5l_buf_8 u_ui (.X(ui[i]), .A(ui_in[i]));
    (* keep *) sg13cmos5l_buf_1 u_oe (.X(uio_oe[i]), .A(rst_n));
  end
  (* keep *) sg13cmos5l_buf_8 u_clk (.X(clb_clk), .A(clk));
  (* keep *) sg13cmos5l_buf_2 u_rst (.X(clb_rst_n), .A(rst_n));
  (* keep *) sg13cmos5l_buf_2 u_ff_en (.X(ff_en), .A(a[5]));

  (* keep *) sg13cmos5l_inv_1 u_a2_n (.Y(a2_n), .A(a[2]));
  (* keep *) sg13cmos5l_inv_1 u_a3_n (.Y(a3_n), .A(a[3]));
  (* keep *) sg13cmos5l_inv_1 u_a6_n (.Y(a6_n), .A(a[6]));
  (* keep *) sg13cmos5l_inv_1 u_a7_n (.Y(a7_n), .A(a[7]));
  (* keep *) sg13cmos5l_and2_1 u_top (.X(top), .A(a[7]), .B(a[6]));

  (* keep *) sg13cmos5l_nor2_1  u_lo0 (.Y(lo[0]), .A(a[1]), .B(a[0]));
  (* keep *) sg13cmos5l_nor2b_1 u_lo1 (.Y(lo[1]), .A(a[1]), .B_N(a[0]));
  (* keep *) sg13cmos5l_nor2b_1 u_lo2 (.Y(lo[2]), .A(a[0]), .B_N(a[1]));
  (* keep *) sg13cmos5l_and2_1  u_lo3 (.X(lo[3]), .A(a[1]), .B(a[0]));
  (* keep *) sg13cmos5l_nor3_1  u_hi0 (.Y(hi[0]), .A(a[3]), .B(a[2]), .C(top));
  (* keep *) sg13cmos5l_nor3_1  u_hi1 (.Y(hi[1]), .A(a[3]), .B(a2_n), .C(top));
  (* keep *) sg13cmos5l_nor3_1  u_hi2 (.Y(hi[2]), .A(a3_n), .B(a[2]), .C(top));
  (* keep *) sg13cmos5l_nor3_1  u_hi3 (.Y(hi[3]), .A(a3_n), .B(a2_n), .C(top));

  for (genvar r = 0; r < N_ROW; r++) begin : g_row
    if (r < 16) begin : g_hi
      (* keep *) sg13cmos5l_nand2_1 u_row (.Y(row_n[r]), .A(lo[r%4]), .B(hi[r/4]));
    end else begin : g_top
      (* keep *) sg13cmos5l_nand2_1 u_row (.Y(row_n[r]), .A(lo[r%4]), .B(top));
    end
  end

  (* keep *) sg13cmos5l_nand3_1 u_tc0 (.Y(top_col_n[0]), .A(top), .B(a3_n), .C(a2_n));
  (* keep *) sg13cmos5l_nand3_1 u_tc1 (.Y(top_col_n[1]), .A(top), .B(a3_n), .C(a[2]));
  (* keep *) sg13cmos5l_nand3_1 u_tc2 (.Y(top_col_n[2]), .A(top), .B(a[3]), .C(a2_n));
  (* keep *) sg13cmos5l_o21ai_1 u_col0 (.Y(col[0]), .A1(a[7]), .A2(a[6]), .B1(top_col_n[0]));
  (* keep *) sg13cmos5l_o21ai_1 u_col1 (.Y(col[1]), .A1(a[7]), .A2(a6_n), .B1(top_col_n[1]));
  (* keep *) sg13cmos5l_o21ai_1 u_col2 (.Y(col[2]), .A1(a7_n), .A2(a[6]), .B1(top_col_n[2]));

  (* keep *) sg13cmos5l_nor2_1  u_word0 (.Y(word0), .A(a[5]), .B(a[4]));
  (* keep *) sg13cmos5l_nor2b_1 u_word2 (.Y(word2), .A(a[4]), .B_N(a[5]));
  (* keep *) sg13cmos5l_nor2b_2 u_write (.Y(write), .A(rst_n), .B_N(clk));

  for (genvar c = 0; c < N_COL; c++) begin : g_col
    (* keep *) sg13cmos5l_nand3_1 u_word0 (.Y(word_n[3*c+0]), .A(col[c]), .B(word0), .C(write));
    (* keep *) sg13cmos5l_nand3_1 u_word1 (.Y(word_n[3*c+1]), .A(col[c]), .B(a[4]), .C(write));
    (* keep *) sg13cmos5l_nand3_1 u_word2 (.Y(word_n[3*c+2]), .A(col[c]), .B(word2), .C(write));
  end
`endif

  // ---------------------------------------------------------------------------
  // The CLBs
  // ---------------------------------------------------------------------------
  wire [15:0] po;

  tlablab_ufpga_array u_array (
`ifdef USE_POWER_PINS
      .VPWR(VPWR), .VGND(VGND),
`endif
      .clk(clb_clk), .rst_n(clb_rst_n),
      .ui(ui), .ui_r({ui[3], ui[1:0]}), .ff_en(ff_en), .row_n(row_n), .word_n(word_n),
      .po(po)
  );

  assign uo_out       = po[7:0];
  assign uio_out[6:0] = po[14:8];
`ifndef SYNTHESIS
  assign uio_out[7]   = po[15];
`else
  (* keep *) sg13cmos5l_buf_1 u_q (.X(uio_out[7]), .A(po[15]));  // the only output that the CLBs use too
`endif

  // List all unused inputs to prevent warnings
  wire _unused = &{ena, 1'b0};

endmodule
