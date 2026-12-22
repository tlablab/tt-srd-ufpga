// A light that runs back and forth over eight LEDs.

module running_light (
  input  logic       clk,
  input  logic       rst_n,
  output logic [7:0] led
);

  logic back;

  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      led  <= 8'b0000_0001;
      back <= 1'b0;
    end else begin
      led <= back ? led >> 1 : led << 1;
      if (led[6] && !back) back <= 1'b1;
      if (led[1] &&  back) back <= 1'b0;
    end

endmodule
