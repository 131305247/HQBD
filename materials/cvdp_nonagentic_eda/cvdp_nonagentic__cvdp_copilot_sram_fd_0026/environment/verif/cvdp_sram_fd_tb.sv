module cvdp_sram_fd_tb ();
   
   localparam DATA_WIDTH = 8;
   localparam ADDR_WIDTH = 4;
   localparam RAM_DEPTH  = 1 << ADDR_WIDTH;
   
   logic  clk, ce, a_we, b_we, a_oe, b_oe;
   logic  [DATA_WIDTH-1:0] a_wdata;  // Write data for Port A
   logic  [DATA_WIDTH-1:0] a_rdata;  // Read data from Port A
   logic  [ADDR_WIDTH-1:0] a_addr;   // Address for Port A
   logic  [DATA_WIDTH-1:0] b_wdata;  // Write data for Port B
   logic  [DATA_WIDTH-1:0] b_rdata;  // Read data from Port B
   logic  [ADDR_WIDTH-1:0] b_addr;   // Address for Port B


cvdp_sram_fd
   #( .DATA_WIDTH(DATA_WIDTH),
      .ADDR_WIDTH(ADDR_WIDTH)
   ) DUT (
      .clk           (clk),
      .ce            (ce),
      .a_we          (a_we),
      .a_oe          (a_oe),
      .a_addr        (a_addr),
      .a_wdata       (a_wdata),
      .a_rdata       (a_rdata),
      .b_we          (b_we),
      .b_oe          (b_oe),
      .b_addr        (b_addr),
      .b_wdata       (b_wdata),
      .b_rdata       (b_rdata)
   );

   initial begin
      clk = 0;
      forever #5 clk = ~clk; 
   end
   
   // VCD Dump
   initial begin
      $dumpfile("cvdp_sram_fd_tb_1.vcd");
      $dumpvars(0, cvdp_sram_fd_tb);
   end
   
   initial begin
      ce     = 0;
      a_we   = 0;
      b_we   = 0;
      a_oe   = 0;
      b_oe   = 0;
      a_addr = 0;
      b_addr = 0;
      a_wdata= 0;
      b_wdata= 0;

      repeat(2) @(posedge clk);

      test_undefined_memory_content();

      repeat(3) begin
         
         test_ce_low();

         test_port_a_write_read();

         test_port_b_write_read();

         test_port_a_read_first();

         test_simultaneous_ops_different_addresses();

         test_simultaneous_ops_same_address();

         test_no_operation_with_ce_high();

         test_boundary_addresses();

         test_data_retention();

      end

      $display("\nAll tests completed successfully.");
      $finish();
   end

   task test_undefined_memory_content();
      begin
         $display("\nTest 0: Verify undefined initial memory content");
         @(negedge clk);
         ce      = 1;
         a_we    = 0;
         a_oe    = 1;
         a_addr  = $random();
         
         @(posedge clk);
         @(posedge clk);
         
      end
   endtask

   task test_ce_low();
      begin
         $display("\nTest 1: Verify behavior when ce is low");
         @(negedge clk);
         ce      = 0;
         a_we    = 1;
         a_oe    = 1;
         b_we    = 1;
         b_oe    = 1;
         a_addr  = $random();
         b_addr  = $random();
         a_wdata = $random();
         b_wdata = $random();
         
         @(posedge clk); 
         @(posedge clk); 
         
         // Return signals to default
         a_we = 0; a_oe = 0;
         b_we = 0; b_oe = 0;
      end
   endtask

   task test_port_a_write_read();
      begin
         $display("\nTest 2: Write and Read on Port A");
         @(negedge clk);
         ce      = 1;
         a_we    = 1;
         a_oe    = 0;
         a_addr  = $random();
         a_wdata = $random();
         
         @(posedge clk); 
         @(posedge clk); 
  
         @(negedge clk);
         a_we    = 0;
         a_oe    = 1;
         
         @(posedge clk); 
         @(posedge clk); 

      end
   endtask

   task test_port_b_write_read();
      begin
         $display("\nTest 3: Write and Read on Port B");
         @(negedge clk);
         ce      = 1;
         b_we    = 1;
         b_oe    = 0;
         b_addr  = $random();
         b_wdata = $random();
         
         @(posedge clk); 
         @(posedge clk); 
    
         @(negedge clk);
         b_we    = 0;
         b_oe    = 1;
         
         @(posedge clk);
         @(posedge clk);
         
      end
   endtask

   task test_port_a_read_first();
      begin
         $display("\nTest 4: Simultaneous Read and Write on Port A with Read-first priority");
         @(negedge clk);
         ce      = 1;
         a_we    = 1;
         a_oe    = 1; 
         a_addr  = $random();
         a_wdata = $random();
  
         @(posedge clk); 
         @(posedge clk);  
         
      end
   endtask

   task test_simultaneous_ops_different_addresses();
      begin
         $display("\nTest 5: Simultaneous operations on both ports (different addresses)");
         @(negedge clk);
         ce      = 1;
         a_we    = 1;
         a_oe    = 0;
         b_we    = 0;
         b_oe    = 1;
         a_addr  = $random();
         b_addr  = $random();
         a_wdata = $random();
         while(a_addr == b_addr) begin
			   b_addr  = $random();
         end

         	 
         @(posedge clk); 
         @(posedge clk); 

      end
   endtask

   task test_simultaneous_ops_same_address();
      begin
         $display("\nTest 6: Simultaneous operations on both ports (same address)");
         @(negedge clk);
         ce      = 1;
         a_we    = 0;
         a_oe    = 1;
         b_we    = 1;
         b_oe    = 0;
         a_addr  = $random();
         b_addr  = a_addr;
         b_wdata = $random();
 
         @(posedge clk); 
         @(posedge clk); 

      end
   endtask

   task test_no_operation_with_ce_high();
      begin
         $display("\nTest 7: Neither read nor write enabled (ce high)");
         @(posedge clk); 
         @(posedge clk); 
    
         @(negedge clk);
         ce      = 1;
         a_we    = 0;
         a_oe    = 0;
         b_we    = 0;
         b_oe    = 0;
         a_addr  = $random();
         b_addr  = $random();
         
         @(posedge clk); 
         @(posedge clk); 
         
      end
   endtask

   task test_boundary_addresses();
      begin
         $display("\nTest 8: Boundary Address Testing");
         @(negedge clk);
         ce      = 1;
         a_we    = 1;
         a_oe    = 0;
         a_addr  = 0;
         a_wdata = $random();
         
         @(posedge clk);
         @(posedge clk);
  
         @(negedge clk);
         a_we    = 0;
         b_we    = 1;
         b_oe    = 0;
         b_addr  = RAM_DEPTH - 1;
         b_wdata = $random();
         
         @(posedge clk);
         @(posedge clk);

      end
   endtask

   task test_data_retention();
      begin
         $display("\nTest 9: Data Retention when ce is high and no operation");
         @(negedge clk);
         ce      = 1;
         a_we    = 1;
         a_oe    = 0;
         a_addr  = $random();
         a_wdata = $random();
         
         @(posedge clk);
         @(posedge clk);
         
         @(negedge clk);
         a_we    = 0;
         a_oe    = 0;
         
         @(posedge clk); 
         @(posedge clk); 
         
         @(negedge clk);
         a_oe    = 1;
         
         @(posedge clk); 
         @(posedge clk); 
         
      end
   endtask

endmodule