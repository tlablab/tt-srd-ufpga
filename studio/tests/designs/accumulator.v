// Plain Verilog, a synchronous reset that is active high, and a register with an enable
module accumulator (
    input  wire       clock,
    input  wire       reset,
    input  wire [3:0] d,
    input  wire       en,
    output wire [3:0] q
);
  reg [3:0] acc;
  always @(posedge clock)
    if (reset) acc <= 4'd0;
    else if (en) acc <= acc + d;
  assign q = acc;
endmodule
