// Packages, structs, functions, loops, parameters and submodules
package colors;
  typedef struct packed {logic valid; logic [1:0] tone;} color_t;
  function automatic logic [1:0] gray(input logic [1:0] b);
    gray = b ^ (b >> 1);
  endfunction
endpackage

module stage #(parameter logic [2:0] START = '0) (input logic clk, rst_n, input colors::color_t d, output colors::color_t q);
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= START; else q <= d;
endmodule

module language (input logic clk, input logic rst_n, input logic [2:0] in, output logic [2:0] out, output logic odd);
  colors::color_t a, b;
  always_comb begin
    a.valid = in[2];
    a.tone  = colors::gray(in[1:0]);
  end
  stage #(.START(3'b101)) u_stage (.clk, .rst_n, .d(a), .q(b));
  assign out = b;
  always_comb begin
    odd = 1'b0;
    for (int i = 0; i < 3; i++) odd ^= b[i];
  end
endmodule
