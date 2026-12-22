module updown (input logic clk, input logic rst_n, input logic up, down, output logic [5:0] v);
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) v <= '0;
    else if (up && !down) v <= v + 1'b1;
    else if (down && !up) v <= v - 1'b1;
endmodule
