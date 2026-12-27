/*
 * Copyright (c) 2026 Samuel Darrall
 * SPDX-License-Identifier: Apache-2.0
 *
 * uFPGA: a micro FPGA fabric for a single Tiny Tapeout tile.
 *
 * 20 LUT4 CLBs in 5 groups of four, made of standard cells only. The groups are
 * five copies of one hard macro (tlablab_ufpga_group, macros/group).
 *
 * Fabric
 *   Inside a group and to the group before it, CLBs are wired directly, as one
 *   chain n = 0..19 that wraps around. Everything else comes into a group on
 *   four lines, each of which carries any input pin or any of the ten exports:
 *   out of CLBs 4g+3 and 4g+1. See tlablab_ufpga_group.sv.
 *   Exports can be combinational, so a configuration CAN make a combinational
 *   loop. uFPGA Studio never does.
 *
 * Pins, rst_n = 1 (run)
 *   ui_in[7:0]             fabric inputs
 *   {uio_out, uo_out}      out of CLBs 3, 7, 11, 15, 19, 1, 5, 9, 13, 17,
 *                          0, 2, 4, 6, 8, 10 (bit 0 first)
 *
 * Pins, rst_n = 0 (configure; the user registers are held at 0)
 *   uio_in[7:0]            address, uio is an input
 *   ui_in[7:0]             data
 *   clk = 1                writes the addressed config word
 *   Address and data must be stable from before clk rises until after it has
 *   fallen, and clk must be low when rst_n changes.
 *
 * Address: {1'b0, group[2:0], word[3:0]}, group = 0-4, word = 0-14
 *          0x80  clears the whole configuration
 *          0xFF  does nothing (so do the other unused ones, up to 0x7F)
 * A write only sets bits: clear first. The configuration is undefined at
 * power-up.
 * Order: clear, then words 12-14 of all groups, then words 2, 5, 8 and 11, then
 * the LUTs. That way, all paths that exist while loading also exist in the
 * finished configuration. In another order, loops can close for some time, and
 * oscillate.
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

  localparam int N_GROUP = 5;
  localparam int N_WORD  = 15;

  // ---------------------------------------------------------------------------
  // Buffers for nets that go everywhere
  // ---------------------------------------------------------------------------
  wire [7:0] ui;
  wire       fabric_clk;  // the whole clock tree of the 20 registers
  wire       fabric_rst_n;
  wire       cfg_mode;

  for (genvar i = 0; i < 8; i++) begin : g_ui
    tlablab_ufpga_buf #(.STRENGTH(4)) u_ui (.a(ui_in[i]), .x(ui[i]));
  end
  tlablab_ufpga_buf #(.STRENGTH(8)) u_clk (.a(clk), .x(fabric_clk));
  tlablab_ufpga_buf #(.STRENGTH(4)) u_rst (.a(rst_n), .x(fabric_rst_n));
`ifdef UFPGA_PDK_CELLS
  /* verilator lint_off PINMISSING */
  (* keep *) sg13cmos5l_inv_4 u_cfg_mode (.Y(cfg_mode), .A(rst_n));
  /* verilator lint_on PINMISSING */
`else
  assign cfg_mode = ~rst_n;
`endif

  // ---------------------------------------------------------------------------
  // Config write strobes
  // ---------------------------------------------------------------------------
  // The write pulse passes one gate per group (or the one for clear), and in the
  // group one per word. All other inputs of these gates are stable during the pulse, so there
  // are no glitches.
  wire [7:0]                     a = uio_in;
  wire                           pulse;
  wire                           clr_sel;
  wire                           clr;
  wire [N_GROUP-1:0]             sel;
  wire [N_GROUP-1:0]             group_n;
  wire [N_WORD-1:0]              word_n;
  wire [7:0]                     d;  // config data, 0 while the fabric runs

`ifdef UFPGA_PDK_CELLS
  /* verilator lint_off PINMISSING */
  (* keep *) sg13cmos5l_nor2b_2 u_pulse   (.Y(pulse), .A(rst_n), .B_N(clk));
  (* keep *) sg13cmos5l_nor2b_1 u_clr_sel (.Y(clr_sel), .A(a[6]), .B_N(a[7]));
  (* keep *) sg13cmos5l_and2_2  u_clr     (.X(clr), .A(pulse), .B(clr_sel));

  wire [3:0] lo, hi;  // a[1:0] == n, a[3:2] == n
  (* keep *) sg13cmos5l_nor2_1  u_lo0 (.Y(lo[0]), .A(a[1]), .B(a[0]));
  (* keep *) sg13cmos5l_nor2b_1 u_lo1 (.Y(lo[1]), .A(a[1]), .B_N(a[0]));
  (* keep *) sg13cmos5l_nor2b_1 u_lo2 (.Y(lo[2]), .A(a[0]), .B_N(a[1]));
  (* keep *) sg13cmos5l_and2_1  u_lo3 (.X(lo[3]), .A(a[1]), .B(a[0]));
  (* keep *) sg13cmos5l_nor2_1  u_hi0 (.Y(hi[0]), .A(a[3]), .B(a[2]));
  (* keep *) sg13cmos5l_nor2b_1 u_hi1 (.Y(hi[1]), .A(a[3]), .B_N(a[2]));
  (* keep *) sg13cmos5l_nor2b_1 u_hi2 (.Y(hi[2]), .A(a[2]), .B_N(a[3]));
  (* keep *) sg13cmos5l_and2_1  u_hi3 (.X(hi[3]), .A(a[3]), .B(a[2]));

  wire [2:0] a_n;
  for (genvar i = 0; i < 3; i++) begin : g_a_n
    (* keep *) sg13cmos5l_inv_1 u_a_n (.Y(a_n[i]), .A(a[4+i]));
  end
  for (genvar g = 0; g < N_GROUP; g++) begin : g_sel
    wire [2:0] m = {g[2] ? a_n[2] : a[6], g[1] ? a_n[1] : a[5], g[0] ? a_n[0] : a[4]};
    (* keep *) sg13cmos5l_nor4_1  u_sel (.Y(sel[g]), .A(a[7]), .B(m[2]), .C(m[1]), .D(m[0]));
    (* keep *) sg13cmos5l_nand2_2 u_group_n (.Y(group_n[g]), .A(pulse), .B(sel[g]));
  end

  for (genvar w = 0; w < N_WORD; w++) begin : g_word
    (* keep *) sg13cmos5l_nand2_2 u_word_n (.Y(word_n[w]), .A(lo[w%4]), .B(hi[w/4]));
  end

  for (genvar i = 0; i < 8; i++) begin : g_d
    wire x;
    (* keep *) sg13cmos5l_and2_1 u_d   (.X(x), .A(ui[i]), .B(cfg_mode));
    (* keep *) sg13cmos5l_buf_4  u_buf (.X(d[i]), .A(x));
  end
  /* verilator lint_on PINMISSING */
`else
  assign pulse   = clk & ~rst_n;
  assign clr_sel = a[7] & ~a[6];
  assign clr     = pulse & clr_sel;
  for (genvar g = 0; g < N_GROUP; g++) begin : g_sel
    assign sel[g]     = a[7:4] == 4'(g);
    assign group_n[g] = ~(pulse & sel[g]);
  end
  for (genvar w = 0; w < N_WORD; w++) begin : g_word
    assign word_n[w] = a[3:0] != 4'(w);
  end
  assign d = ui & {8{cfg_mode}};
`endif

  // ---------------------------------------------------------------------------
  // The groups
  // ---------------------------------------------------------------------------
  /* verilator lint_off UNOPTFLAT */
  wire [4*N_GROUP-1:0] out;
  wire [2*N_GROUP-1:0] ex;
  /* verilator lint_on UNOPTFLAT */
  wire [4*N_GROUP-1:0] q;

  for (genvar g = 0; g < N_GROUP; g++) begin : g_group
    localparam int BELOW = (g + N_GROUP - 1) % N_GROUP;
    tlablab_ufpga_group u_group (
        .clk(fabric_clk), .rst_n(fabric_rst_n), .clr(clr), .group_n(group_n[g]), .word_n(word_n), .d(d), .ui(ui),
        .ex(ex), .q_below(q[4*BELOW+:4]), .out(out[4*g+:4]), .q(q[4*g+:4])
    );
    tlablab_ufpga_buf #(.STRENGTH(4)) u_ex3 (.a(out[4*g+3]), .x(ex[g]));
    tlablab_ufpga_buf #(.STRENGTH(4)) u_ex1 (.a(out[4*g+1]), .x(ex[N_GROUP+g]));
  end

  wire [15:0] pins = {out[10], out[8], out[6], out[4], out[2], out[0], ex};
`ifdef UFPGA_PDK_CELLS
  /* verilator lint_off PINMISSING */
  // Not tlablab_ufpga_buf: Yosys would put another buffer between it and the pin
  for (genvar i = 0; i < 8; i++) begin : g_pin
    (* keep *) sg13cmos5l_buf_1 u_oe  (.X(uio_oe[i]), .A(rst_n));
    (* keep *) sg13cmos5l_buf_1 u_uo  (.X(uo_out[i]), .A(pins[i]));
    (* keep *) sg13cmos5l_buf_1 u_uio (.X(uio_out[i]), .A(pins[8+i]));
  end
  /* verilator lint_on PINMISSING */
`else
  assign uio_oe = {8{rst_n}};
  assign {uio_out, uo_out} = pins;
`endif

  // List all unused inputs to prevent warnings
  wire _unused = &{ena, 1'b0};

endmodule
