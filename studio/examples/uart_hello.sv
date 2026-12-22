// Sends "Hi!" over and over as serial data: 8 data bits,
// no parity, one stop bit, one bit per clock.

module uart_hello (
  input  logic clk,
  input  logic rst_n,
  output logic tx
);

  // Sent from the right: start bit, data, stop bit
  localparam logic [31:0] FRAMES = {
    2'b11,               // pause
    1'b1, 8'h21, 1'b0,   // !
    1'b1, 8'h69, 1'b0,   // i
    1'b1, 8'h48, 1'b0    // H
  };

  logic [4:0] index;

  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) index <= '0;
    else        index <= index + 1'b1;

  assign tx = FRAMES[index];

endmodule
