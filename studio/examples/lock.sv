// A combination lock: enter 3, 9, 6, each with a rising
// edge of `enter`.

module lock (
  input  logic       clk,
  input  logic       rst_n,
  input  logic [3:0] key,
  input  logic       enter,
  output logic       unlocked,
  output logic [1:0] progress
);

  typedef enum logic [1:0] {FIRST, SECOND, THIRD, OPEN} state_t;

  state_t state;
  logic   last;

  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      state <= FIRST;
      last  <= 1'b0;
    end else begin
      last <= enter;
      if (enter && !last)
        case (state)
          FIRST:  state <= key == 4'd3 ? SECOND : FIRST;
          SECOND: state <= key == 4'd9 ? THIRD  : FIRST;
          THIRD:  state <= key == 4'd6 ? OPEN   : FIRST;
          OPEN:   state <= FIRST;
        endcase
    end

  assign unlocked = state == OPEN;
  assign progress = state;

endmodule
