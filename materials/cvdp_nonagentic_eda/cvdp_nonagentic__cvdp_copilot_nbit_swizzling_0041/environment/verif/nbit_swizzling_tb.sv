module nbit_swizzling_tb;
    // Parameter to define the data width
parameter DATA_WIDTH = 16;

reg [DATA_WIDTH-1:0] data_in;		    // Input data
reg [1:0] sel;				            // Selection signal for different swizzling modes			
wire [DATA_WIDTH-1:0] data_out;		    // Output data after swizzling

integer i;				                // Loop variable                           



nbit_swizzling#(.DATA_WIDTH(DATA_WIDTH)) uut_nbit_sizling (
    .data_in(data_in),
    .sel(sel),
    .data_out(data_out)
);


initial begin
    repeat(1000) begin
      sel = 2'b00;
      data_in = $urandom_range(DATA_WIDTH,(2**DATA_WIDTH)-1);
      #10; 
      $display("-----------------------------------------------------------------------------------------------------------");
      $display("%t sel = %h, data_in = %h, data_out = %h, expected_data_out = %h", $time, sel, data_in, data_out,expected_data_out);
    end
    repeat(1000) begin
      sel = 2'b01;
      data_in = $urandom_range(DATA_WIDTH,(2**DATA_WIDTH)-1);
      #10; 
      $display("-----------------------------------------------------------------------------------------------------------");
      $display("%t sel = %h, data_in = %h, data_out = %h", $time, sel, data_in, data_out);
    end
    repeat(1000) begin
      sel = 2'b10;
      data_in = $urandom_range(DATA_WIDTH,(2**DATA_WIDTH)-1);
      #10; 
      $display("-----------------------------------------------------------------------------------------------------------");
      $display("%t sel = %h, data_in = %h, data_out = %h", $time, sel, data_in, data_out);    
    end
    repeat(1000) begin
      sel = 2'b11;
      data_in = $urandom_range(DATA_WIDTH,(2**DATA_WIDTH)-1);
      #10; 
      $display("-----------------------------------------------------------------------------------------------------------");
      $display("%t sel = %h, data_in = %h, data_out = %h", $time, sel, data_in, data_out);
    end
end

initial begin
$dumpfile("dump.vcd");
$dumpvars(0,nbit_swizzling_tb);
end
    
endmodule