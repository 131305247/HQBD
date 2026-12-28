module cascaded_adder_tb;

  // Testbench parameters
  parameter int IN_DATA_WIDTH = 16;
  parameter int IN_DATA_NS = 4;
  parameter [IN_DATA_NS-1:0] REG = 4'b1010;
  parameter NUM_SAMPLES = 100;

  // Local parameters
  localparam int INPUT_WIDTH = IN_DATA_WIDTH * IN_DATA_NS;
  localparam int OUTPUT_WIDTH = IN_DATA_WIDTH + $clog2(IN_DATA_NS);
  localparam INPUT_CYCLES = (count_ones(REG) == 0) ? 1 :  
                            (count_ones(REG) == 1) ? 1 : (count_ones(REG));

  // Signals
  logic                                           clk                = 0;
  logic                                           srst                  ;
  logic                                           i_valid               ;
  logic [ INPUT_WIDTH-1:0]                        i_data                ;
  logic                                           o_valid               ;
  logic [OUTPUT_WIDTH-1:0]                        o_data                ;
  logic                                           give_input         = 0; // Signal to enable data input
  logic [((INPUT_CYCLES>=2)?INPUT_CYCLES-2:0) :0] give_input_reg        ; // Shift register for input control
  logic [31:0]                                    i_valid_cnt           ;

  // DUT instantiation
  cascaded_adder #(
    .IN_DATA_WIDTH(IN_DATA_WIDTH),
    .IN_DATA_NS(IN_DATA_NS),
    .REG(REG)
  ) dut (
    .clk(clk),
    .srst(srst),
    .i_valid(i_valid),
    .i_data(i_data),
    .o_valid(o_valid),
    .o_data(o_data)
  );


  // Clock generation: Toggle clock every 1ns (Clock Period = 2ns)
  always
    #1 clk = ~clk;


  // Initial block to define testbench stimulus
  initial
  begin
    // ---------------------------------------------------------------------
    // Step 1: Initialize the signals
    // ---------------------------------------------------------------------
    give_input = '0;

    // ---------------------------------------------------------------------
    // Step 2: Apply reset
    // Keep the reset signal low for 20 clock cycles, then release it.
    // ---------------------------------------------------------------------
    srst = 1'b1;
    repeat(20) @(posedge clk);
    srst = 1'b0;
    repeat(20) @(posedge clk);

    $display("Applying stimulus . . .");

    give_input = 1'b1; // Start input signal

    // ---------------------------------------------------------------------
    // Step 3: Process multiple samples
    // Wait for NUM_SAMPLES valids, then disable input
    // ---------------------------------------------------------------------

    wait(i_valid_cnt == NUM_SAMPLES)
    give_input = 1'b0;

    repeat(count_ones(REG)+2) @(posedge clk);

    $display("Stimulus has been applied!");
    

    // Wait for one more clock cycle before terminating the simulation
    @(posedge clk);

    $finish;
  end

  always_ff @(posedge clk)
    if (srst)
      give_input_reg <= 1'b0;
    else if (!(|give_input_reg))
      give_input_reg <= (INPUT_CYCLES > 2) ? {give_input,{INPUT_CYCLES-2{1'b0}}} : {give_input};
    else if (INPUT_CYCLES >= 2)
      give_input_reg <= {1'b0,give_input_reg} >> 1;

  always_ff @(posedge clk)
    if (srst)
      i_valid_cnt <= '0;
    else if (i_valid) begin
      i_valid_cnt <= i_valid_cnt + 1;
    end

  always_ff @(posedge clk)
    if (srst)
      i_valid <= '0;
    else if (give_input_reg[0] && (i_valid_cnt != NUM_SAMPLES))
      i_valid <= $urandom_range(0,1);
    else
      i_valid <= '0;

  always_ff @(posedge clk)
    if (srst)
      i_data <= '0; // Reset input data
    else if (give_input_reg[0])
      i_data <= generate_random_input(); // Assign random values

  function automatic logic [INPUT_WIDTH-1:0] generate_random_input();
    logic [IN_DATA_WIDTH-1:0] input_array [0:IN_DATA_NS-1];
    logic [INPUT_WIDTH-1:0] flattened_data='0;
    begin
      for (int i = 0; i < IN_DATA_NS; i++) begin
        input_array[i] = $urandom_range(0, (1 << IN_DATA_WIDTH) - 1);
        flattened_data = flattened_data | (input_array[i] << (i * IN_DATA_WIDTH));
      end
      return flattened_data;
    end
  endfunction

  // Function to count number of set bits in REG
  function automatic int count_ones(bit [IN_DATA_NS-1:0] reg_value);
       int count;
       count = 0;
       for (int i = 0; i < IN_DATA_NS; i++) begin
           if (reg_value[i]) count++;
       end
       return count;
   endfunction


endmodule