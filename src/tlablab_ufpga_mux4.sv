/*
 * Copyright (c) 2026 Samuel Darrall
 * SPDX-License-Identifier: Apache-2.0
 *
 * tlablab_ufpga_mux4: 4:1 multiplexer, x = a[s].
 *
 * Synthesis gets the PDK's mux4 cell directly: the PDK gives Yosys no mux4
 * mapping, so ABC builds the CLB's 9 multiplexers from AND/OR gates at about
 * twice the area. Simulation (Icarus, Verilator) gets the behavioural model.
 */

`default_nettype none

module tlablab_ufpga_mux4 (
    input  wire [3:0] a,
    input  wire [1:0] s,
    output wire       x
);

`ifdef SYNTHESIS
  sg13cmos5l_mux4_1 u_mux (
      .A0(a[0]),
      .A1(a[1]),
      .A2(a[2]),
      .A3(a[3]),
      .S0(s[0]),
      .S1(s[1]),
      .X (x)
  );
`else
  assign x = a[s];
`endif

endmodule
