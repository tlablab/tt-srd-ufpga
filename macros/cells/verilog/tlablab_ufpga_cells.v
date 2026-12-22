/// sta-blackbox
/*
 * Copyright (c) 2026 Samuel Darrall
 * SPDX-License-Identifier: Apache-2.0
 *
 * Functional models of the uFPGA custom leaf cells (macros/cells).
 * Config bits are written while WL = 1 / WLB = 0 and have no reset.
 */
`ifndef TLABLAB_UFPGA_CELLS_V
`define TLABLAB_UFPGA_CELLS_V
`default_nettype none
`ifdef TLABLAB_UFPGA_BLACKBOX
 `define UFPGA_BB (* blackbox *)
`else
 `define UFPGA_BB
`endif

// Two LUT quarters: 2 x 4 config bits, each with a 4:1 multiplexer: Ox = !cfgx[{S1,S0}]
`UFPGA_BB module tlablab_ufpga_lut8 (
`ifdef USE_POWER_PINS
    inout wire VDD, inout wire VSS,
`endif
    input wire BL0, BL1, BL2, BL3, WL0, WLB0, WL1, WLB1, S0, S0B, S1, S1B, output wire O0, O1);
`ifndef TLABLAB_UFPGA_BLACKBOX
  reg [3:0] cfg0, cfg1;
  always @* if (WL0) cfg0 = {BL3, BL2, BL1, BL0};
  always @* if (WL1) cfg1 = {BL3, BL2, BL1, BL0};
  assign O0 = ~cfg0[{S1, S0}];
  assign O1 = ~cfg1[{S1, S0}];
  wire _unused = &{1'b0, WLB0, WLB1, S0B, S1B};
`endif
endmodule

// 2 config bits + 4:1 multiplexer + buffer: Y = A[cfg]. The bits are written from the data inputs: cfg = {A0, A1}
`UFPGA_BB module tlablab_ufpga_imux4 (
`ifdef USE_POWER_PINS
    inout wire VDD, inout wire VSS,
`endif
    input wire A0, A1, A2, A3, WL, WLB, output wire Y, YB);
`ifndef TLABLAB_UFPGA_BLACKBOX
  reg [1:0] cfg;
  wire [3:0] a = {A3, A2, A1, A0};
  always @* if (WL) cfg = {A0, A1};
  assign Y  = a[cfg];
  assign YB = ~a[cfg];
  wire _unused = &{1'b0, WLB};
`endif
endmodule

// 4:1 multiplexer + inverter: Y = !A[{S1,S0}]
`UFPGA_BB module tlablab_ufpga_mux4i (
`ifdef USE_POWER_PINS
    inout wire VDD, inout wire VSS,
`endif
    input wire A0, A1, A2, A3, S0, S0B, S1, S1B, output wire Y);
`ifndef TLABLAB_UFPGA_BLACKBOX
  wire [3:0] a = {A3, A2, A1, A0};
  assign Y = ~a[{S1, S0}];
  wire _unused = &{1'b0, S0B, S1B};
`endif
endmodule

// 1 config bit + 2:1 multiplexer + buffer: X = cfg ? A1 : A0
`UFPGA_BB module tlablab_ufpga_omux2 (
`ifdef USE_POWER_PINS
    inout wire VDD, inout wire VSS,
`endif
    input wire A0, A1, BL, WL, WLB, output wire X);
`ifndef TLABLAB_UFPGA_BLACKBOX
  reg cfg;
  always @* if (WL) cfg = BL;
  assign X = cfg ? A1 : A0;
  wire _unused = &{1'b0, WLB};
`endif
endmodule

`undef UFPGA_BB
`default_nettype wire
`endif
