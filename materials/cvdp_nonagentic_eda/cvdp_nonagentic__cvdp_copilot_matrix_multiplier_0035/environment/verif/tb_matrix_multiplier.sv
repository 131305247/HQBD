module tb_matrix_multiplier ();
  parameter ROW_A = 2;
  parameter COL_A = 3;
  parameter ROW_B = 3;
  parameter COL_B = 2;
  parameter INPUT_DATA_WIDTH  = 8                                   ;
  parameter OUTPUT_DATA_WIDTH = (INPUT_DATA_WIDTH*2) + $clog2(COL_A);
  parameter NUM_SAMPLES = 1000;
  parameter FULL_THROUGHPUT = 1;

  logic                                               clk                  = 0;
  logic                                               srst                    ;
  logic                                               valid_in                ;
  logic [ROW_A-1:0][COL_A-1:0][ INPUT_DATA_WIDTH-1:0] matrix_a                ;
  logic [ROW_B-1:0][COL_B-1:0][ INPUT_DATA_WIDTH-1:0] matrix_b                ;
  logic                                               valid_out               ;
  logic [ROW_A-1:0][COL_B-1:0][OUTPUT_DATA_WIDTH-1:0] matrix_c                ;
  logic                                               give_input           = 0;
  logic                                               give_input_reg          ;
  logic [     31:0]                                   valid_in_cnt            ;

  matrix_multiplier #(
    .ROW_A           (ROW_A           ),
    .COL_A           (COL_A           ),
    .ROW_B           (ROW_B           ),
    .COL_B           (COL_B           ),
    .INPUT_DATA_WIDTH(INPUT_DATA_WIDTH)
  ) matrix_multiplier_inst (
    .clk      (clk      ),
    .srst     (srst     ),
    .valid_in (valid_in ),
    .matrix_a (matrix_a ),
    .matrix_b (matrix_b ),
    .valid_out(valid_out),
    .matrix_c (matrix_c ) 
  );

  always
    #1 clk = ~clk;

  initial
  begin
    give_input = '0;
    srst = 1'b0;
    #10;
    srst = 1'b1;
    repeat(20) @(posedge clk);
    srst = 1'b0;
    repeat(20) @(posedge clk);

    give_input = 1'b1;

    $display("Applying Stimulus . . . .");
    wait(valid_in_cnt == NUM_SAMPLES)
    give_input = 1'b0;

    repeat($clog2(COL_A)+2) @(posedge clk);

    $display("Stimulus has been applied!");

    repeat (20)@(posedge clk);

    $finish;
  end

  always_ff @(posedge clk)
    if (srst)
      give_input_reg <= 1'b0;
    else
      give_input_reg <= give_input;

  always_ff @(posedge clk)
    if (srst)
      valid_in_cnt <= '0;
    else if (valid_in) begin
      valid_in_cnt <= valid_in_cnt + 1;
    end

  always_ff @(posedge clk)
    if (srst)
      valid_in <= '0;
    else if (give_input_reg && (valid_in_cnt != NUM_SAMPLES))
      valid_in <= FULL_THROUGHPUT ? 1 : $urandom_range(0,1);
    else
      valid_in <= '0;

  always_ff @(posedge clk)
    if (srst)
      matrix_a <= '0;
    else if (give_input_reg)
      matrix_a <= generate_random_matrix_a();

  always_ff @(posedge clk)
    if (srst)
      matrix_b <= '0;
    else if (give_input_reg)
      matrix_b <= generate_random_matrix_b();

  function automatic logic [(ROW_A * COL_A * INPUT_DATA_WIDTH)-1:0] generate_random_matrix_a();
    logic [(ROW_A * COL_A * INPUT_DATA_WIDTH)-1:0] random_matrix;
    begin
      for (int index = 0; index < ROW_A * COL_A; index++) begin
        random_matrix[index * INPUT_DATA_WIDTH +: INPUT_DATA_WIDTH] = $urandom_range((1 << INPUT_DATA_WIDTH) - 1, 0);
      end
      return random_matrix;
    end
  endfunction


  function automatic logic [(ROW_B * COL_B * INPUT_DATA_WIDTH)-1:0] generate_random_matrix_b();
    logic [(ROW_B * COL_B * INPUT_DATA_WIDTH)-1:0] random_matrix;
    begin
      for (int index = 0; index < ROW_B * COL_B; index++) begin
        random_matrix[index * INPUT_DATA_WIDTH +: INPUT_DATA_WIDTH] = $urandom_range((1 << INPUT_DATA_WIDTH) - 1, 0);
      end
      return random_matrix;
    end
  endfunction

endmodule