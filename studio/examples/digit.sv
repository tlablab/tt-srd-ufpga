// Counts 0 to 9 on a 7-segment digit, such as the one
// on the Tiny Tapeout demo board, with segments a to g
// on uo_out[0] to uo_out[6].

module digit (
  input  logic       clk,
  input  logic       rst_n,
  (* pins = "uo_out[6:0]" *)
  output logic [6:0] segments
);

  logic [3:0] value;

  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n)          value <= 4'd0;
    else if (value == 9) value <= 4'd0;
    else                 value <= value + 1'b1;

  always_comb
    case (value)           // gfedcba
      4'd0:    segments = 7'b0111111;
      4'd1:    segments = 7'b0000110;
      4'd2:    segments = 7'b1011011;
      4'd3:    segments = 7'b1001111;
      4'd4:    segments = 7'b1100110;
      4'd5:    segments = 7'b1101101;
      4'd6:    segments = 7'b1111101;
      4'd7:    segments = 7'b0000111;
      4'd8:    segments = 7'b1111111;
      4'd9:    segments = 7'b1101111;
      default: segments = 7'b0000000;
    endcase

endmodule
