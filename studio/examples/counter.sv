// An 8-bit counter with an enable.
//
// Switch `en` on, at the right or on its pin above the
// fabric, and press Run.

module counter (
  input  logic       clk,
  input  logic       rst_n,
  input  logic       en,
  output logic [7:0] count
);

  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n)  count <= '0;
    else if (en) count <= count + 1'b1;

endmodule
