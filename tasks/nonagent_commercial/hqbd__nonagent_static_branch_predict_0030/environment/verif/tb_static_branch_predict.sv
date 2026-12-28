module tb_static_branch_predict;

  // Parameters and signals for testing
  logic [31:0] fetch_rdata_i;
  logic [31:0] fetch_pc_i;
  logic [31:0] register_addr_i;
  logic fetch_valid_i;
  logic predict_branch_taken_o;
  logic [31:0] predict_branch_pc_o;

  // Instantiate the Device Under Test (DUT)
  static_branch_predict uut (
    .fetch_rdata_i(fetch_rdata_i),
    .fetch_pc_i(fetch_pc_i),
    .register_addr_i(register_addr_i),
    .fetch_valid_i(fetch_valid_i),
    .predict_branch_taken_o(predict_branch_taken_o),
    .predict_branch_pc_o(predict_branch_pc_o)
  );

  
  task run_test_case(
    input logic [31:0] test_instr,          
    input logic [31:0] test_pc,             
    input logic [31:0] test_register_operand,
    input logic test_valid,                 
    input logic expected_taken,             
    input logic [31:0] expected_pc,         
    input string case_name                  
  );
    begin
      fetch_rdata_i = test_instr;
      fetch_pc_i = test_pc;
      fetch_valid_i = test_valid;
      register_addr_i = test_register_operand;
      #10;  
     
      $display("Running test case: %s", case_name);
      $display("%s - fetch_rdata_i = %0h, fetch_pc_i = %0h, Valid = %b", case_name, test_instr, test_pc, test_valid);
      $display("%s - Expected taken = %b, Actual taken = %b ", case_name, expected_taken, predict_branch_taken_o);
      $display("%s - Expected PC = %0h, Actual PC = %0h", case_name, expected_pc, predict_branch_pc_o);
    end
  endtask

  
  initial begin
    $dumpfile("static_branch_predict.vcd");  
    $dumpvars(0, tb_static_branch_predict);  
  end

  
  initial begin
    $display("Starting testbench for Static Branch Predictor...");
    run_test_case(32'h8C218363, 32'h00001000, 32'h00000000,1'b1, "Branch taken, PC offset negative (B-type),[BEQ]");
    run_test_case(32'h6C2183E3, 32'h00001000, 32'h00000000,1'b1, "Branch taken, PC offset positive (B-type)[BEQ]");
    run_test_case(32'h926CF16F, 32'h00001000, 32'h00000000,1'b1, "Jump taken (J-type) with negative offset[JAL]"); 
    run_test_case(32'h126CF16F, 32'h00001000, 32'h00000000,1'b1, "Jump taken (J-type) with positive offset[JAL]"); 
    run_test_case(32'hF63101E7, 32'h00001000, 32'h00000000,1'b1, "Jump taken (J-type) with negative offset[JALR]"); 
    run_test_case(32'h763101E7, 32'h00001000, 32'h00000000,1'b1, "Jump taken (J-type) with positive offset[JALR]"); 
    run_test_case(32'h4840006F, 32'h00001000, 32'h00000000,1'b1, "Compressed Jump taken (J-type) with positive offset[C.J]"); 
    run_test_case(32'h484000EF, 32'h00001000, 32'h00000000,1'b1, "Compressed Jump taken (J-type) with positive offset[C.JAL]"); 
    run_test_case(32'h08040A63, 32'h00001000, 32'h00000000,1'b1, "Compressed Branch Taken , PC offset positive(B-type)[C.BEQZ]"); 
    run_test_case(32'h00000001, 32'h00002000, 32'h00000000,1'b0, "Invalid fetch (not valid)");
    run_test_case(32'h00000000, 32'h00002000, 32'h00000000,1'b1, "No branch or jump");
    run_test_case(32'hfe000e63, 32'h00001000, 32'h00000000,1'b1, "Branch taken, PC offset negative (B-type)[BEQ]"); 
    #100;  
    $finish;
  end

endmodule 