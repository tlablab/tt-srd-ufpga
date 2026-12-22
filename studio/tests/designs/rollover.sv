// A long carry chain that rolls over soon after the reset, and registers that start at 1
module rollover (input logic clk, input logic rst_n, output logic led, output logic low);
  logic [23:0] count;
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) count <= 24'hFFFFA5;
    else        count <= count + 1'b1;
  assign led = count[23];
  assign low = count[3];
endmodule
