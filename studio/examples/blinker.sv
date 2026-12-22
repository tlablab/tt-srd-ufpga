// A 40-bit counter nearly fills the chip. At 50 MHz the
// LED changes every 3 hours.

module blinker (
  input  logic clk,
  input  logic rst_n,
  output logic led
);

  logic [39:0] count;

  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) count <= '0;
    else        count <= count + 1'b1;

  assign led = count[39];

endmodule
