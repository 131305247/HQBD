module cascaded_adder #(
    parameter int IN_DATA_WIDTH = 16,  // Width of each input data
    parameter int IN_DATA_NS = 4       // Number of input data elements
) (
   input  logic clk,
   input  logic rst_n,
   input  logic i_valid, 
   input  logic [IN_DATA_WIDTH*IN_DATA_NS-1:0] i_data,  // Flattened input data array
   output logic o_valid,
   output logic [(IN_DATA_WIDTH+$clog2(IN_DATA_NS))-1:0] o_data // Output data (sum)
);

   // Internal signals for the adder tree
   logic [IN_DATA_WIDTH*IN_DATA_NS-1:0] i_data_ff;                             // Flattened input data array register
   logic [IN_DATA_WIDTH-1:0] in_data_2d [IN_DATA_NS-1:0];                      // Intermediate 2D array
   logic [(IN_DATA_WIDTH+$clog2(IN_DATA_NS))-1:0] sum_stage [IN_DATA_NS-1:0];  // Intermediate sum array
   logic valid_ff;
   
   always_ff @(posedge clk or negedge rst_n) begin : reg_indata
	   if(!rst_n) begin
		   i_data_ff <= 0 ;
	   end
	   else begin
		   if(i_valid) begin
			   i_data_ff <= i_data;
		   end
	   end
   end

   // Convert flattened input to 2D array
   always_comb begin
       for (int i = 0; i < IN_DATA_NS; i++) begin : conv_1d_to_2d
           in_data_2d[i] = i_data_ff[(i+1)*IN_DATA_WIDTH-1 -: IN_DATA_WIDTH];
       end
   end
   // Initial stage: assign input data to the first stage of the adder tree
   always_comb begin
    `ifndef BUG_0
       sum_stage[0] = in_data_2d[0];
    `else 
       sum_stage[0] = in_data_2d[1];
    `endif
       for (int i = 1; i < IN_DATA_NS; i++) begin
       `ifndef BUG_1
           sum_stage[i] = sum_stage[i-1] + in_data_2d[i];
       `else 
           sum_stage[i] = sum_stage[i-1] - in_data_2d[i];
       `endif
       end
   end

   always_ff @(posedge clk or negedge rst_n) begin :reg_valid
      if(!rst_n) begin
         valid_ff <= 1'b0;
         o_valid  <= 1'b0;
      end
      else begin
         valid_ff <= i_valid;
         o_valid  <= valid_ff;
      end
   end

   always_ff @(posedge clk or negedge rst_n) begin : reg_outdata
      if(!rst_n) begin
         o_data <= 0 ; 
      end
      else begin
         o_data <= sum_stage[IN_DATA_NS-1];
      end
      
      
   end

endmodule