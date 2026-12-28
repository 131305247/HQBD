`timescale 1ns/1ps
module perceptron_gates (
   input  logic clk,                  // Posedge clock
   input  logic rst_n,                // Negedge reset
   input  logic signed [3:0] x1,        // First Input of the Perceptron
   input  logic signed [3:0] x2,        // Second Input of the Perceptron
   input  logic learning_rate,          // Learning rate (alpha)
   input  logic signed [3:0] threshold, // Threshold value
   input  logic [1:0] gate_select,      // Gate selection for target values
   output logic signed [3:0] percep_w1, // Trained Weight 1 
   output logic signed [3:0] percep_w2, // Trained Weight 2
   output logic signed [3:0] percep_bias, // Trained Bias
   output logic [3:0] present_addr,     // Current address in microcode ROM
   output logic stop,                   // Condition to indicate no learning has occurred(i.e. no weight change between iterations)
   output logic [2:0] input_index,      // Vector to track the selection of target for a given input combination for a gate
   output logic signed [3:0] y_in,       // Calculated Response
   output logic signed [3:0] y,          // Calculated Response obtained by comparing y_in against a threshold value
   output logic signed [3:0] prev_percep_wt_1, // Value of Weight 1 during a previous iteration
   output logic signed [3:0] prev_percep_wt_2, // Value of Weight 2 during a previous iteration
   output logic signed [3:0] prev_percep_bias  // Value of Bias during a previous iteration
);

   logic [15:0] microcode_rom [0:5];
   logic [3:0]  next_addr;
   logic [3:0]  train_action;
   logic [3:0]  microcode_addr;
   logic [15:0] microinstruction;
   logic signed [3:0] t1, t2, t3, t4;
   
   gate_target dut (
       .gate_select(gate_select),
       .o_1(t1),
       .o_2(t2),
       .o_3(t3),
       .o_4(t4)
   );

   logic signed [3:0] percep_wt_1_reg;
   logic signed [3:0] percep_wt_2_reg;
   logic signed [3:0] percep_bias_reg;

   logic signed [3:0] target;
   logic signed [3:0] prev_wt1_update;
   logic signed [3:0] prev_wt2_update;
   logic signed [3:0] prev_bias_update;
   
   logic signed [3:0] wt1_update;
   logic signed [3:0] wt2_update;
   logic signed [3:0] bias_update;
   logic [7:0] epoch_counter;
   
   `ifdef BUG_0
      initial begin
         $display("BUG_0 is ACTIVE");
      end
   `else
      initial begin
         $display("BUG_0 is NOT ACTIVE");
      end
   `endif

   `ifdef BUG_1
      initial begin
         $display("BUG_1 is ACTIVE");
      end
   `else
      initial begin
         $display("BUG_1 is NOT ACTIVE");
      end
   `endif

   `ifdef BUG_2
      initial begin
         $display("BUG_2 is ACTIVE");
      end
   `else
      initial begin
         $display("BUG_2 is NOT ACTIVE");
      end
   `endif

   `ifdef BUG_3
      initial begin
         $display("BUG_3 is ACTIVE");
      end
   `else
      initial begin
         $display("BUG_3 is NOT ACTIVE");
      end
   `endif

   `ifdef BUG_4
      initial begin
         $display("BUG_4 is ACTIVE");
      end
   `else
      initial begin
         $display("BUG_4 is NOT ACTIVE");
      end
   `endif

   `ifdef BUG_5
      initial begin
         $display("BUG_5 is ACTIVE");
      end
   `else
      initial begin
         $display("BUG_5 is NOT ACTIVE");
      end
   `endif

   `ifdef BUG_6
      initial begin
         $display("BUG_6 is ACTIVE");
      end
   `else
      initial begin
         $display("BUG_6 is NOT ACTIVE");
      end
   `endif

   `ifdef BUG_7
      initial begin
         $display("BUG_7 is ACTIVE");
      end
   `else
      initial begin
         $display("BUG_7 is NOT ACTIVE");
      end
   `endif

   `ifdef BUG_8
      initial begin
         $display("BUG_8 is ACTIVE");
      end
   `else
      initial begin
         $display("BUG_8 is NOT ACTIVE");
      end
   `endif
   
   `ifndef BUG_0
      initial begin 
         microcode_rom[0] = 16'b0001_0000_0000_0000; 
         microcode_rom[1] = 16'b0010_0001_0000_0000; 
         microcode_rom[2] = 16'b0011_0010_0000_0000; 
         microcode_rom[3] = 16'b0100_0011_0000_0000; 
         microcode_rom[4] = 16'b0101_0100_0000_0000; 
         microcode_rom[5] = 16'b0000_0101_0000_0000; 
      end 
   `else
      initial begin 
         microcode_rom[0] = 16'b0000_0000_0000_0000; 
         microcode_rom[1] = 16'b0000_0000_0000_0000; 
         microcode_rom[2] = 16'b0000_0000_0000_0000; 
         microcode_rom[3] = 16'b0000_0000_0000_0000; 
         microcode_rom[4] = 16'b0000_0000_0000_0000; 
         microcode_rom[5] = 16'b0000_0000_0000_0000; 
      end
   `endif 
   
   `ifndef BUG_1 
      always @(*) begin
         microinstruction = microcode_rom[microcode_addr];
         next_addr        = microinstruction[15:12];
         train_action     = microinstruction[11:8];
      end
   `else
      always @(*) begin
         microinstruction = microcode_rom[microcode_addr];
         next_addr        = microinstruction[15:10];
         train_action     = microinstruction[9:0];
      end
   `endif
   
   `ifndef BUG_2
      always @(posedge clk or negedge rst_n) begin
         if (!rst_n) begin
            present_addr    <= 4'd0;
            microcode_addr  <= 4'd0;
            percep_wt_1_reg <= 4'd0;
            percep_wt_2_reg <= 4'd0;
            percep_bias_reg <= 4'd0;
            input_index     <= 2'd0;
            stop            <= 1'b0;
         end else begin
            present_addr    <= next_addr;
            microcode_addr  <= present_addr;
         end
      end
   `else
      always @(posedge clk or negedge rst_n) begin
         if (!rst_n) begin
            present_addr    <= 4'd0;
            microcode_addr  <= 4'd0;
            percep_wt_1_reg <= 4'd0;
            percep_wt_2_reg <= 4'd0;
            percep_bias_reg <= 4'd0;
            input_index     <= 2'd0;
            stop            <= 1'b0;
         end else begin
            present_addr    <= 4'd0;
            microcode_addr  <= 4'd0;
         end
      end
   `endif
   
   assign prev_percep_wt_1 = prev_wt1_update;
   assign prev_percep_wt_2 = prev_wt2_update;
   assign prev_percep_bias = prev_bias_update;
   
   always @(*) begin
      case (train_action)
         `ifndef BUG_3
            4'd0:  begin 
                      percep_wt_1_reg = 4'd0;
                      percep_wt_2_reg = 4'd0;
                      percep_bias_reg = 4'd0;
                      stop = 1'b0;
                      next_addr = next_addr + 4'd0;
                      y_in = 4'd0;
                      y    = 4'd0;
                      prev_wt1_update = 4'd0;
                      prev_wt2_update = 4'd0;
                      prev_bias_update = 4'd0;
                      input_index = 0;
                      target = 0;
                      wt1_update = 0;
                      wt2_update = 0;
                      bias_update = 0;
                      epoch_counter = 0;
                   end
         `else
            4'd0:  begin 
                      percep_wt_1_reg = 4'd0;
                      percep_wt_2_reg = 4'd0;
                      percep_bias_reg = 4'd0;
                      stop = 1'b0;
                      next_addr = 4'd15;
                      y_in = 4'd0;
                      y    = 4'd0;
                      prev_wt1_update = 4'd15;
                      prev_wt2_update = 4'd15;
                      prev_bias_update = 4'd15;
                      input_index = 7;
                      target = 0;
                      wt1_update = 15;
                      wt2_update = 15;
                      bias_update = 15;
                      epoch_counter = 0;
                   end
         `endif
         `ifndef BUG_4     
            4'd1 : begin 
                      y_in = percep_bias_reg + (x1 * percep_wt_1_reg) + (x2 * percep_wt_2_reg); 
                      if (y_in > threshold)
                         y = 4'd1;
                      else if (y_in >= -threshold && y_in <= threshold)
                         y = 4'd0;
                      else
                         y = -4'd1;
                   
                      percep_wt_1_reg  = percep_wt_1_reg  + 4'd0;
                      percep_wt_2_reg  = percep_wt_2_reg  + 4'd0;
                      percep_bias_reg  = percep_bias_reg  + 4'd0;
                      prev_wt1_update  = prev_wt1_update  + 4'd0;
                      prev_wt2_update  = prev_wt2_update  + 4'd0;
                      prev_bias_update = prev_bias_update + 4'd0;
                      input_index = input_index + 0;
                      next_addr = next_addr + 4'd0;
                      stop = stop + 1'b0;
                      target = target + 4'd0;
                      wt1_update = wt1_update + 4'd0;
                      wt2_update = wt2_update + 4'd0;
                      bias_update = bias_update + 4'd0;
                      epoch_counter = epoch_counter + 0;
                   end
          `else
                   4'd1 : begin 
                      y_in = percep_bias_reg + (x1 * percep_wt_1_reg) + (x2 * percep_wt_2_reg); 
                      if (y_in > threshold)
                         y = 4'd0;
                      else if (y_in >= -threshold && y_in <= threshold)
                         y = 4'd0;
                      else
                         y = 4'd0;
                   
                      percep_wt_1_reg  = percep_wt_1_reg  + 4'd0;
                      percep_wt_2_reg  = percep_wt_2_reg  + 4'd0;
                      percep_bias_reg  = percep_bias_reg  + 4'd0;
                      prev_wt1_update  = prev_wt1_update  + 4'd0;
                      prev_wt2_update  = prev_wt2_update  + 4'd0;
                      prev_bias_update = prev_bias_update + 4'd0;
                      input_index = input_index + 0;
                      next_addr = next_addr + 4'd0;
                      stop = 0;
                      target = 0;
                      wt1_update = 0;
                      wt2_update = 0;
                      bias_update = 0;
                      epoch_counter = 0;
                   end
         `endif
         `ifndef BUG_5
            4'd2 : begin
                      if(input_index == 0)
                           target = t1;
                      else if(input_index == 1)
                           target = t2;
                      else if(input_index == 2)
                           target = t3;
                      else if(input_index == 3)
                           target = t4;
                      else begin
                           input_index = 0;
                           target = 0;
                      end
                      stop = stop + 1'b0;
                      input_index = input_index + 0;
                      next_addr = next_addr + 4'd0;
                      target = target + 4'd0;
                      prev_wt1_update  = prev_wt1_update  + 4'd0;
                      prev_wt2_update  = prev_wt2_update  + 4'd0;
                      prev_bias_update = prev_bias_update + 4'd0;
                      
                      percep_wt_1_reg = percep_wt_1_reg + 4'd0;
                      percep_wt_2_reg = percep_wt_2_reg + 4'd0;
                      percep_bias_reg = percep_bias_reg + 4'd0;
                      y_in = y_in + 4'd0;
                      y = y + 4'd0;
                      wt1_update = wt1_update + 4'd0;
                      wt2_update = wt2_update + 4'd0;
                      bias_update = bias_update + 4'd0;
                      epoch_counter = epoch_counter + 0;
                   end
         `else
                   4'd2 : begin
                      if(input_index == 0)
                           target = t4;
                      else if(input_index == 1)
                           target = t4;
                      else if(input_index == 2)
                           target = t4;
                      else if(input_index == 3)
                           target = t4;
                      else begin
                           input_index = 3;
                           target = t4;
                      end
                      stop = stop + 1'b1;
                      input_index = input_index + 1;
                      next_addr = next_addr + 4'd1;
                      target = target + 4'd1;
                      prev_wt1_update  = prev_wt1_update  + 4'd1;
                      prev_wt2_update  = prev_wt2_update  + 4'd1;
                      prev_bias_update = prev_bias_update + 4'd1;
                      
                      percep_wt_1_reg = percep_wt_1_reg + 4'd0;
                      percep_wt_2_reg = percep_wt_2_reg + 4'd0;
                      percep_bias_reg = percep_bias_reg + 4'd0;
                      y_in = y_in + 4'd0;
                      y = y + 4'd0;
                      wt1_update = wt1_update + 4'd0;
                      wt2_update = wt2_update + 4'd0;
                      bias_update = bias_update + 4'd0;
                      epoch_counter = epoch_counter + 0;
                   end
         `endif

         `ifndef BUG_6
            4'd3 : begin
                      if (y != target) begin
                           wt1_update = learning_rate * x1 * target;
                           wt2_update = learning_rate * x2 * target;
                           bias_update = learning_rate * target;
                      end else begin
                           wt1_update = 0;
                           wt2_update = 0;
                           bias_update = 0;
                      end    
                      percep_wt_1_reg = percep_wt_1_reg + wt1_update;
                      percep_wt_2_reg = percep_wt_2_reg + wt2_update;
                      percep_bias_reg = percep_bias_reg + bias_update;
                      prev_wt1_update  = prev_wt1_update  + 4'd0;
                      prev_wt2_update  = prev_wt2_update  + 4'd0;
                      prev_bias_update = prev_bias_update + 4'd0;
                      y_in = y_in + 4'd0;
                      y = y + 4'd0;
                      stop = stop + 1'b0;
                      input_index = input_index + 0;
                      next_addr = next_addr + 4'd0;
                      target = target + 4'd0;
                      epoch_counter = epoch_counter + 0;
                   end
         `else
            4'd3 : begin
                      if (y != target) begin
                           wt1_update = 0;
                           wt2_update = 0;
                           bias_update = 0;
                      end else begin
                           wt1_update = 1;
                           wt2_update = 1;
                           bias_update = 1;
                      end    
                      percep_wt_1_reg = 4'hF;
                      percep_wt_2_reg = 4'hF;
                      percep_bias_reg = 4'hF;
                      prev_wt1_update  = prev_wt1_update  + 4'd0;
                      prev_wt2_update  = prev_wt2_update  + 4'd0;
                      prev_bias_update = prev_bias_update + 4'd0;
                      y_in = y_in + 4'd0;
                      y = y + 4'd0;
                      stop = 1'b1;
                      input_index = input_index + 0;
                      next_addr = next_addr + 4'd0;
                      target = target + 4'd0;
                      epoch_counter = epoch_counter + 0;
                   end
         `endif

         `ifndef BUG_7
            4'd4 : begin
                      if ((prev_wt1_update == wt1_update) & (prev_wt2_update == wt2_update) & (input_index == 4'd3)) begin 
                           epoch_counter = 0;
                           stop = 1'b1; 
                           input_index = 0;
                           next_addr = 4'd0;
                           percep_wt_1_reg = percep_wt_1_reg + 4'd0;
                           percep_wt_2_reg = percep_wt_2_reg + 4'd0;
                           percep_bias_reg = percep_bias_reg + 4'd0;
                           prev_wt1_update = prev_wt1_update + 4'd0;
                           prev_wt2_update = prev_wt2_update + 4'd0;
                           prev_bias_update = prev_bias_update + 4'd0;
                           y_in = y_in + 4'd0;
                           y = y + 4'd0;
                           target = target + 4'd0;
                           wt1_update = wt1_update + 4'd0;
                           wt2_update = wt2_update + 4'd0;
                           bias_update = bias_update + 4'd0;
                      end else begin
                           stop = 1'b0;
                           input_index = input_index + 0;
                           epoch_counter = epoch_counter + 1;
                           next_addr = 4'd5;
                           percep_wt_1_reg = percep_wt_1_reg + 4'd0;
                           percep_wt_2_reg = percep_wt_2_reg + 4'd0;
                           percep_bias_reg = percep_bias_reg + 4'd0;
                           prev_wt1_update = prev_wt1_update + 4'd0;
                           prev_wt2_update = prev_wt2_update + 4'd0;
                           prev_bias_update = prev_bias_update + 4'd0;
                           y_in = y_in + 4'd0;
                           y = y + 4'd0;
                           target = target + 4'd0;
                           wt1_update = wt1_update + 4'd0;
                           wt2_update = wt2_update + 4'd0;
                           bias_update = bias_update + 4'd0;
                      end
                   end
         `else
            4'd4 : begin
                      if ((prev_wt1_update == wt1_update) & (prev_wt2_update == wt2_update) & (input_index == 4'd3)) begin 
                           epoch_counter = 7;
                           stop = 1'b0; 
                           input_index = 4;
                           next_addr = 4'd4;
                           percep_wt_1_reg = 4'd15;
                           percep_wt_2_reg = 4'd15;
                           percep_bias_reg = 4'd15;
                           prev_wt1_update = 4'd15;
                           prev_wt2_update = 4'd15;
                           prev_bias_update = 4'd15;
                           y_in = y_in + 4'd0;
                           y = y + 4'd0;
                           target = target + 4'd0;
                           wt1_update = wt1_update + 4'd0;
                           wt2_update = wt2_update + 4'd0;
                           bias_update = bias_update + 4'd0;
                      end else begin
                           stop = 1'b0;
                           input_index = input_index + 5;
                           epoch_counter = epoch_counter + 5;
                           next_addr = 4'd4;
                           percep_wt_1_reg = percep_wt_1_reg + 4'd0;
                           percep_wt_2_reg = percep_wt_2_reg + 4'd0;
                           percep_bias_reg = percep_bias_reg + 4'd0;
                           prev_wt1_update = prev_wt1_update + 4'd0;
                           prev_wt2_update = prev_wt2_update + 4'd0;
                           prev_bias_update = prev_bias_update + 4'd0;
                           y_in = y_in + 4'd0;
                           y = y + 4'd0;
                           target = target + 4'd0;
                           wt1_update = wt1_update + 4'd0;
                           wt2_update = wt2_update + 4'd0;
                           bias_update = bias_update + 4'd0;
                      end
                   end
         `endif
         `ifndef BUG_8
            4'd5 : begin
                      percep_wt_1_reg = percep_wt_1_reg + 4'd0;
                      percep_wt_2_reg = percep_wt_2_reg + 4'd0;
                      percep_bias_reg = percep_bias_reg + 4'd0;
                      prev_wt1_update  = wt1_update;
                      prev_wt2_update  = wt2_update;
                      prev_bias_update = bias_update;
                      next_addr = 4'd1;
                      input_index = input_index + 1;
                      stop = stop + 1'b0;
                      epoch_counter = epoch_counter + 0;
                      y_in = y_in + 4'd0;
                      y = y + 4'd0;
                      target = target + 4'd0;
                      wt1_update = wt1_update + 4'd0;
                      wt2_update = wt2_update + 4'd0;
                      bias_update = bias_update + 4'd0;
                   end   
         `else
            4'd5 : begin
                      percep_wt_1_reg = 4'd15;
                      percep_wt_2_reg = 4'd15;
                      percep_bias_reg = 4'd15;
                      prev_wt1_update  = 4'd15;
                      prev_wt2_update  = 4'd15;
                      prev_bias_update = 4'd15;
                      next_addr = 4'd1;
                      input_index = input_index + 5;
                      stop = 1;
                      epoch_counter = epoch_counter + 6;
                      y_in = y_in + 4'd4;
                      y = y + 4'd5;
                      target = target + 4'd3;
                      wt1_update = wt1_update + 4'd0;
                      wt2_update = wt2_update + 4'd0;
                      bias_update = bias_update + 4'd0;
                   end   
         `endif
         default : begin
                      next_addr = next_addr + 4'd0;
                      percep_wt_1_reg = percep_wt_1_reg + 4'd0;
                      percep_wt_2_reg = percep_wt_2_reg + 4'd0;
                      percep_bias_reg = percep_bias_reg + 4'd0;
                      prev_wt1_update = prev_wt1_update + 4'd0;
                      prev_wt2_update = prev_wt2_update + 4'd0;
                      prev_bias_update = prev_bias_update + 4'd0;
                      stop = stop + 1'b0;
                      y_in = y_in + 4'd0;
                      y = y + 4'd0;
                      input_index = input_index + 0;
                      target = target + 4'd0;
                      wt1_update = wt1_update + 4'd0;
                      wt2_update = wt2_update + 4'd0;
                      bias_update = bias_update + 4'd0;
                      epoch_counter = epoch_counter + 0;
                   end
      endcase
   end
   assign percep_w1 = percep_wt_1_reg;
   assign percep_w2 = percep_wt_2_reg;
   assign percep_bias = percep_bias_reg;

endmodule

`timescale 1ns/1ps
module gate_target(
   input  logic [1:0] gate_select,
   output logic signed [3:0] o_1,
   output logic signed [3:0] o_2,
   output logic signed [3:0] o_3,
   output logic signed [3:0] o_4
);
   always @(*) begin
      case(gate_select)
         2'b00 : begin 
                   o_1 =  1; 
                   o_2 = -1; 
                   o_3 = -1; 
                   o_4 = -1; 
                 end
         2'b01 : begin 
                   o_1 =  1; 
                   o_2 =  1; 
                   o_3 =  1; 
                   o_4 = -1; 
                 end
         2'b10 : begin 
                   o_1 =  1; 
                   o_2 =  1; 
                   o_3 =  1; 
                   o_4 = -1; 
                 end
         2'b11 : begin 
                   o_1 =  1; 
                   o_2 = -1; 
                   o_3 = -1; 
                   o_4 = -1; 
                 end
         default : begin
                      o_1 =  0; 
                      o_2 =  0; 
                      o_3 =  0; 
                      o_4 =  0; 
                   end
      endcase
   end
endmodule
