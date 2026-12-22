// Adds two 4-bit numbers.

module adder (
  input  logic       clk,
  input  logic [3:0] a,
  input  logic [3:0] b,
  output logic [4:0] sum
);

  always_ff @(posedge clk)
    sum <= a + b;

endmodule
