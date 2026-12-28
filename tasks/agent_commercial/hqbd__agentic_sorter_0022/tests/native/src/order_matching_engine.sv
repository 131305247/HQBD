`timescale 1ns/1ps
module order_matching_engine #(
    parameter PRICE_WIDTH = 16  // width of the price field
)(
    input                      clk,
    input                      rst,
    input                      start,         // start matching operation
    input  [8*PRICE_WIDTH-1:0] bid_orders,    // 8 bid orders (flat vector)
    input  [8*PRICE_WIDTH-1:0] ask_orders,    // 8 ask orders (flat vector)
    output reg                 match_valid,   // high if a match occurs
    output reg [PRICE_WIDTH-1:0] matched_price, // matched price (best ask)
    output reg                 done,          // matching engine done
    output reg                 latency_error  // asserted if latency ≠ 20 cycles
);

  // Internal wires for sorting engine outputs and done signals.
  wire bid_done;
  wire [8*PRICE_WIDTH-1:0] sorted_bid;
  wire ask_done;
  wire [8*PRICE_WIDTH-1:0] sorted_ask;

  // A control signal to trigger the sorting engines.
  reg sort_start;

  //-------------------------------------------------------------------------
  // Instantiate the sorting engines
  //-------------------------------------------------------------------------
  // Bid sorter: sorts bid orders in ascending order so that the highest bid
  // is at element index 7.
  sorting_engine #(.WIDTH(PRICE_WIDTH)) bid_sorter (
    .clk(clk),
    .rst(rst),
    .start(sort_start),
    .in_data(bid_orders),
    .done(bid_done),
    .out_data(sorted_bid)
  );

  // Ask sorter: sorts ask orders in ascending order so that the lowest ask
  // is at element index 0.
  sorting_engine #(.WIDTH(PRICE_WIDTH)) ask_sorter (
    .clk(clk),
    .rst(rst),
    .start(sort_start),
    .in_data(ask_orders),
    .done(ask_done),
    .out_data(sorted_ask)
  );

  //-------------------------------------------------------------------------
  // FSM for the matching engine
  //-------------------------------------------------------------------------
  // We use a simple FSM with three states:
  //  - S_IDLE: Wait for the matching engine start signal.
  //  - S_WAIT_SORT: Trigger the sorting engines and count clock cycles until both are done.
  //  - S_DONE: Compute matching result and verify that latency is exactly 20 cycles.
  //-------------------------------------------------------------------------
  typedef enum logic [1:0] {
    S_IDLE      = 2'b00,
    S_WAIT_SORT = 2'b01,
    S_DONE      = 2'b10
  } state_t;

  state_t state, next_state;
  reg [5:0] latency_counter;  // counts clock cycles (sufficient for a count of 20)

  // Registers to hold the best bid and best ask.
  reg [PRICE_WIDTH-1:0] best_bid;
  reg [PRICE_WIDTH-1:0] best_ask;

  // Sequential FSM: state transition and latency counter update.
  always @(posedge clk or posedge rst) begin
    if (rst) begin	
      state           <= S_IDLE;
      latency_counter <= 0;
    end else begin
      state <= next_state;
	  `ifndef BUG_0
      if (state == S_WAIT_SORT)
	  `else
      if (state != S_DONE)
	  `endif
        latency_counter <= latency_counter + 1;
      else
        latency_counter <= 0;
    end
  end

  // Combinational FSM logic.
  always @(*) begin
    // Default assignments.
    next_state = state;
    sort_start = 0;
    done       = 0;
    // By default, no matching decision is made.
    match_valid   = 0;
    matched_price = 0;
    latency_error = 0;

    case (state)
      S_IDLE: begin
        // Wait in IDLE until a start is asserted.
        if (start) begin
          // Trigger sorting engines for one cycle.
          next_state = S_WAIT_SORT;
		  
          `ifndef BUG_1
          sort_start = 1;
		  `endif
        end
      end

      S_WAIT_SORT: begin
	    `ifdef BUG_1
        sort_start = 1;		
		`endif
        // Stay in WAIT_SORT until both sorting engines are done.
        if (bid_done && ask_done) begin
          // Extract best bid and best ask.
          // For bids, sorted in ascending order, the highest is at index 7.
          best_bid = sorted_bid[7*PRICE_WIDTH +: PRICE_WIDTH];
          // For asks, the lowest ask is at index 0.
          best_ask = sorted_ask[0*PRICE_WIDTH +: PRICE_WIDTH];
          next_state = S_DONE;
        end
      end

      S_DONE: begin
        // Perform matching: if best bid >= best ask, we have a match.
        `ifndef BUG_2
        if (best_bid >= best_ask) begin
		`else
        if (best_bid == best_ask) begin
		`endif
          match_valid   = 1;
          matched_price = best_ask; // Match price is chosen as best ask.
        end
        // Verify latency: if the latency counter is not equal to 20, flag an error.
        `ifndef BUG_3
        if (latency_counter != 20)
		`else
        if (latency_counter != 21)
		`endif
          latency_error = 1;
        else
          latency_error = 0;

        // Assert done.
        done = 1;
        // Return to IDLE for the next matching cycle.
        next_state = S_IDLE;
      end

      default: next_state = S_IDLE;
    endcase
  end

endmodule