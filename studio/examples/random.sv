// The PRBS-15 test pattern: a 15-bit shift register that
// feeds itself. It repeats after 2^15 - 1 clocks.

module random (
  input  logic clk,
  input  logic rst_n,
  output logic noise
);

  logic [14:0] s;

  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) s <= '0;
    else        s <= {s[13:0], ~(s[14] ^ s[13])};

  assign noise = s[14];

endmodule
