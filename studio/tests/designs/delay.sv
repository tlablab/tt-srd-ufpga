module delay #(parameter int N = 40) (input logic clk, input logic rst_n, input logic d, output logic q);
  logic [N-1:0] s;
  always_ff @(posedge clk) if (!rst_n) s <= '0; else s <= {s[N-2:0], d};
  assign q = s[N-1];
endmodule
