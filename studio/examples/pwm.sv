// Pulse-width modulation: `led` is on for `duty` of
// every 256 clocks. Turn the speed up to see it as
// brightness.
//
// As `duty` rarely changes, its bits need not be used in
// the same clock. Saying so with the attribute makes the
// design much easier to place.

module pwm (
  input  logic       clk,
  input  logic       rst_n,
  (* rarely_changes *)
  input  logic [7:0] duty,
  output logic       led
);

  logic [7:0] count;

  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) count <= '0;
    else        count <= count + 1'b1;

  assign led = count < duty;

endmodule
