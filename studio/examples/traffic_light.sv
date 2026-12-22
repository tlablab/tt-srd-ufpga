// A crossing: the main road stays green until a car
// waits on the side road.

module traffic_light (
  input  logic       clk,
  input  logic       rst_n,
  input  logic       car,
  output logic [2:0] main_road,  // red, yellow, green
  output logic [2:0] side_road
);

  typedef enum logic [1:0] {MAIN_GREEN, MAIN_YELLOW, SIDE_GREEN, SIDE_YELLOW} state_t;

  state_t     state;
  logic [2:0] timer;

  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      state <= MAIN_GREEN;
      timer <= '0;
    end else begin
      timer <= timer + 1'b1;
      case (state)
        MAIN_GREEN:  if (car && timer == 7) state <= MAIN_YELLOW;
        MAIN_YELLOW: if (timer[1:0] == 3)   state <= SIDE_GREEN;
        SIDE_GREEN:  if (timer == 7)        state <= SIDE_YELLOW;
        SIDE_YELLOW: if (timer[1:0] == 3)   state <= MAIN_GREEN;
      endcase
    end

  assign main_road = {state == SIDE_GREEN || state == SIDE_YELLOW, state == MAIN_YELLOW, state == MAIN_GREEN};
  assign side_road = {state == MAIN_GREEN || state == MAIN_YELLOW, state == SIDE_YELLOW, state == SIDE_GREEN};

endmodule
