// A 15-bit counter nearly fills the chip. At 50 MHz the
// LED changes every 0.3 ms: clock it slower to see it blink.

module blinker (
  input  logic clk,
  input  logic rst_n,
  output logic led
);

  logic [14:0] count;

  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) count <= '0;
    else        count <= count + 1'b1;

  assign led = count[14];

endmodule
