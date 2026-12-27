/*
 * Copyright (c) 2026 Samuel Darrall
 * SPDX-License-Identifier: Apache-2.0
 *
 * The small circuits that the uFPGA consists of. With UFPGA_PDK_CELLS defined
 * (src/config.json) they are standard cells of sg13cmos5l_stdcell; otherwise the
 * same logic for simulation. Every cell is instantiated, buffers too: each has a
 * fixed place in src/config.json, which is found by instance name.
 */

`default_nettype none

/*
 * One configuration bit: 9 sites, where the PDK's smallest latch takes 15.
 * clr = 1 clears it, wl = 1 sets it if d = 1. Writing a 0 leaves it as it is,
 * so everything has to be cleared before it is written. wl and clr must not be
 * 1 together, and d must be stable from before wl rises until after it falls.
 */
module tlablab_ufpga_cfg (
    input  wire clr,
    input  wire wl,
    input  wire d,
    output wire q
);
`ifdef UFPGA_PDK_CELLS
  wire qn;
  // src/ufpga.sdc finds both by name
  /* verilator lint_off PINMISSING */  // power pins
  (* keep *) sg13cmos5l_a21oi_1 u_set (.Y(qn), .A1(d), .A2(wl), .B1(q));
  (* keep *) sg13cmos5l_nor2_1  u_clr (.Y(q), .A(qn), .B(clr));
  /* verilator lint_on PINMISSING */
`else
  reg bit_r;
  /* verilator lint_off LATCH */
  always @* begin
    if (clr)         bit_r = 1'b0;
    else if (wl & d) bit_r = 1'b1;
  end
  /* verilator lint_on LATCH */
  assign q = bit_r;
`endif
endmodule

/*
 * Multiplexer with 4**L inputs, y = a[s], from 4:1 multiplexers. A tree of
 * a22oi cells is a little smaller, but has twice as many pins, and the router
 * runs out of Metal2 to reach them.
 */
module tlablab_ufpga_mux #(
    parameter int L = 1  // 1 or 2
) (
    input  wire [4**L-1:0] a,
    input  wire [2*L-1:0]  s,
    output wire            y
);
`ifdef UFPGA_PDK_CELLS
  /* verilator lint_off PINMISSING */
  wire [3:0] m;
  if (L == 1) begin : g_1
    assign m = a;
  end else begin : g_2
    for (genvar i = 0; i < 4; i++) begin : g_mux
      (* keep *) sg13cmos5l_mux4_1 u_mux (
          .X(m[i]), .A0(a[4*i]), .A1(a[4*i+1]), .A2(a[4*i+2]), .A3(a[4*i+3]), .S0(s[0]), .S1(s[1])
      );
    end
  end
  (* keep *) sg13cmos5l_mux4_1 u_mux (
      .X(y), .A0(m[0]), .A1(m[1]), .A2(m[2]), .A3(m[3]), .S0(s[2*L-2]), .S1(s[2*L-1])
  );
  /* verilator lint_on PINMISSING */
`else
  assign y = a[s];
`endif
endmodule

/* Buffer of a given strength. */
module tlablab_ufpga_buf #(
    parameter int STRENGTH = 1
) (
    input  wire a,
    output wire x
);
`ifdef UFPGA_PDK_CELLS
  /* verilator lint_off PINMISSING */
  if (STRENGTH == 1)      begin : g_1 (* keep *) sg13cmos5l_buf_1 u_buf (.X(x), .A(a)); end
  else if (STRENGTH == 2) begin : g_2 (* keep *) sg13cmos5l_buf_2 u_buf (.X(x), .A(a)); end
  else if (STRENGTH == 4) begin : g_4 (* keep *) sg13cmos5l_buf_4 u_buf (.X(x), .A(a)); end
  else                    begin : g_8 (* keep *) sg13cmos5l_buf_8 u_buf (.X(x), .A(a)); end
  /* verilator lint_on PINMISSING */
`else
  assign x = a;
`endif
endmodule
