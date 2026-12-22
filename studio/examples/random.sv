// The PRBS-31 test pattern: a 31-bit shift register that
// feeds itself. It repeats after 2^31 - 1 clocks.

module random (
  input  logic clk,
  input  logic rst_n,
  output logic noise
);

  logic [30:0] s;

  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) s <= '0;
    else        s <= {s[29:0], ~(s[30] ^ s[27])};

  assign noise = s[30];

endmodule
