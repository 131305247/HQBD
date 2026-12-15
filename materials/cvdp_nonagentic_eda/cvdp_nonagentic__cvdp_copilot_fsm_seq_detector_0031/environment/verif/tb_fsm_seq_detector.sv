module tb_fsm_seq_detector;

  logic clk_in, rst_in, seq_in;
  logic seq_detected;
  
  // Sequencer Generation Signal Declaration
  logic [7:0] Pattern0  = 8'b10110001; // Fixed Patterns 0 to 16 to feed DUT
  logic [7:0] Pattern1  = 8'b10100111;
  logic [7:0] Pattern2  = 8'b10110001;
  logic [7:0] Pattern3  = 8'b10011100;
  logic [7:0] Pattern4  = 8'b10011100;
  logic [7:0] Pattern5  = 8'b01010011;
  logic [7:0] Pattern6  = 8'b10010011;
  logic [7:0] Pattern7  = 8'b01111111;
  logic [7:0] Pattern8  = 8'b10110001;
  logic [7:0] Pattern9  = 8'b01010011;
  logic [7:0] Pattern10 = 8'b10110001;  
  logic [7:0] Pattern11 = 8'b10110100;  
  logic [7:0] Pattern12 = 8'b10110010;  
  logic [7:0] Pattern13 = 8'b00000000;  
  logic [7:0] Pattern14 = 8'b10110000;  
  logic [7:0] Pattern15 = 8'b10110001;  
  logic [7:0] Pattern16 = 8'b01100011;  
  logic [135:0] complete_pat;
  logic start_seq;

  parameter [4:0] Length = 8;
  parameter [Length-1:0] informed_seq = 8'b10110001;

  fsm_seq_detector uut (
    .clk_in(clk_in), 
    .rst_in(rst_in), 
    .seq_in(seq_in), 
    .seq_detected(seq_detected)
  );
   
  initial clk_in = 1;   
  always #5 clk_in = ~clk_in;
  
  assign complete_pat = { Pattern0, Pattern1, Pattern2, Pattern3, Pattern4, Pattern5, Pattern6, Pattern7, Pattern8, Pattern9, Pattern10, Pattern11, Pattern12, Pattern13, Pattern14, Pattern15, Pattern16 }; 

  integer i;

  task run_test_case();
    begin
      $display("Starting Test Case: Full Sequence Test");
      seq_in <= 0;
      start_seq <= 0;
      rst_in <= 1;
      
      repeat (5) @(posedge clk_in);
      rst_in <= 0;
      start_seq <= 1;
      for (i = 0; i < 136; i = i + 1) begin
        seq_in <= complete_pat[135 - i];
        @(posedge clk_in);
      end
      repeat (3) @(posedge clk_in);
    end
  endtask

  task run_test_case_sequence_at_end();
    begin
      $display("Starting Test Case: Sequence at End");
      seq_in <= 0;
      start_seq <= 0;
      rst_in <= 1;
      
      repeat (5) @(posedge clk_in);
      rst_in <= 0;
      start_seq <= 1;
      for (i = 0; i < 8; i = i + 1) begin
        seq_in <= $random;
        @(posedge clk_in);
      end
      for (i = 0; i < 8; i = i + 1) begin
        seq_in <= informed_seq[7 - i];
        @(posedge clk_in);
      end
      repeat (3) @(posedge clk_in);
    end
  endtask

  task run_test_case_sequence_at_start();
    begin
      $display("Starting Test Case: Sequence at Start");
      seq_in <= 0;
      start_seq <= 0;
      rst_in <= 1;
      
      repeat (5) @(posedge clk_in);
      rst_in <= 0;
      start_seq <= 1;
      for (i = 0; i < 8; i = i + 1) begin
        seq_in <= informed_seq[7 - i];
        @(posedge clk_in);
      end
      for (i = 0; i < 8; i = i + 1) begin
        seq_in <= $random;
        @(posedge clk_in);
      end
      repeat (3) @(posedge clk_in);
    end
  endtask

  task run_test_case_sequence_in_middle();
    begin
      $display("Starting Test Case: Sequence in Middle");
      seq_in <= 0;
      start_seq <= 0;
      rst_in <= 1;
      
      repeat (5) @(posedge clk_in);
      rst_in <= 0;
      start_seq <= 1;
      for (i = 0; i < 8; i = i + 1) begin
        seq_in <= $random;
        @(posedge clk_in);
      end
      for (i = 0; i < 8; i = i + 1) begin
        seq_in <= informed_seq[7 - i];
        @(posedge clk_in);
      end
      for (i = 0; i < 8; i = i + 1) begin
        seq_in <= $random;
        @(posedge clk_in);
      end
      repeat (3) @(posedge clk_in);
    end
  endtask

  task run_test_case_overlapping_sequences();
    begin
      $display("Starting Test Case: Overlapping Sequences");
      seq_in <= 0;
      start_seq <= 0;
      rst_in <= 1;
      
      repeat (5) @(posedge clk_in);
      rst_in <= 0;
      start_seq <= 1;
      for (i = 0; i < 16; i = i + 1) begin
        seq_in <= complete_pat[15 - i];
        @(posedge clk_in);
      end
      repeat (3) @(posedge clk_in);
    end
  endtask

  initial begin
    run_test_case();
    run_test_case_sequence_at_end();
    run_test_case_sequence_at_start();
    run_test_case_sequence_in_middle();
    run_test_case_overlapping_sequences();
    $finish;
  end

  always @(negedge clk_in) begin
    $display("Time: %0t | reset input: %b | sequence input: %b | sequence detected out: %b ", 
             $time, rst_in, seq_in, seq_detected);
  end

  initial begin
    $dumpfile("test.vcd");
    $dumpvars(0);
  end

endmodule