// Tiny Tapeout's port names, which fix the pins
module tt_um_fixed (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);
  reg [2:0] n;
  always @(posedge clk) if (!rst_n) n <= 0; else if (ui_in[0]) n <= n + 1'b1;
  assign uo_out  = {5'b0, n};
  assign uio_out = 0;
  assign uio_oe  = 0;
  wire _unused = &{ena, uio_in, ui_in[7:1], 1'b0};
endmodule
