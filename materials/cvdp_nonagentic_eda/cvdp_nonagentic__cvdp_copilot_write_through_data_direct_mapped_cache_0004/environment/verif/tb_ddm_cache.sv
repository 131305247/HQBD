module tb_ddm_cache;

  logic clk;
  logic rst_n;
  logic [31:0] cpu_addr;
  logic [31:0] cpu_dout;
  logic cpu_strobe;
  logic cpu_rw;
  logic uncached;
  logic [31:0] mem_dout;
  logic mem_ready;
  logic [31:0] cpu_din;
  logic [31:0] mem_din;
  logic cpu_ready;
  logic mem_strobe;
  logic mem_rw;
  logic [31:0] mem_addr;
  logic cache_hit;
  logic cache_miss;
  logic [31:0] d_data_dout;

  ddm_cache dut (
    .clk(clk),
    .rst_n(rst_n),
    .cpu_addr(cpu_addr),
    .cpu_dout(cpu_dout),
    .cpu_strobe(cpu_strobe),
    .cpu_rw(cpu_rw),
    .uncached(uncached),
    .mem_dout(mem_dout),
    .mem_ready(mem_ready),
    .cpu_din(cpu_din),
    .mem_din(mem_din),
    .cpu_ready(cpu_ready),
    .mem_strobe(mem_strobe),
    .mem_rw(mem_rw),
    .mem_addr(mem_addr),
    .cache_hit(cache_hit),
    .cache_miss(cache_miss),
    .d_data_dout(d_data_dout)
  );

  always begin
    #5 clk = ~clk;
  end

  
  initial begin
    clk = 0;
    rst_n = 0;
    cpu_addr = 32'h00000000;
    cpu_dout = 32'h12345678;
    cpu_strobe = 0;
    cpu_rw = 0;
    uncached = 0;
    mem_dout = 32'h00000000;
    mem_ready = 1;

    #10 rst_n = 1;
    #10;

    $display("Test case 1: Cache Read Miss (CPU address 0x00000000)");
    cpu_addr = 32'h00000000;
    cpu_dout = 32'h12345678;
    cpu_strobe = 1;
    cpu_rw = 0;
    uncached = 0;
    mem_dout = 32'h11111111;
    #10;
    cpu_strobe = 0;
    #50;
    
    $display("Test case 2: Cache Write (CPU address 0x00000004)");
    cpu_addr = 32'h00000004;
    cpu_dout = 32'hAABBCCDD;
    cpu_strobe = 1;
    cpu_rw = 1;
    uncached = 0;
    #10;
    cpu_strobe = 0;
    #10;
    
    $display("Test case 3: Cache Read Hit (CPU address 0x00000000, should hit cached data)");
    cpu_addr = 32'h00000000;
    cpu_strobe = 1;
    cpu_rw = 0;
    uncached = 0;
    #10;
    cpu_strobe = 0;
    #10;
        
    $display("Test case 4: Cache Write and Read After Reset");
    rst_n = 0;
    #10;
    rst_n = 1;
    #10;
    cpu_addr = 32'h00000010;
    cpu_dout = 32'hA1A2A3A4;
    cpu_strobe = 1;
    cpu_rw = 1;
    uncached = 0;
    #10;
    cpu_strobe = 0;
    #10;  
    #10;
    cpu_addr = 32'h00000010;
    cpu_strobe = 1;
    cpu_rw = 0;
    #10;
    cpu_strobe = 0;
        
    $display("Test case 5: Edge case - Read after multiple writes");
    cpu_addr = 32'h00000014;
    cpu_dout = 32'hDEADBEEF;
    cpu_strobe = 1;
    cpu_rw = 1; 
    uncached = 0; 
    #10;
    cpu_rw = 0;
    cpu_strobe = 0;
    #10;  
    
    cpu_addr = 32'h00000014;
    cpu_dout = 32'hFACEFEED;
    cpu_strobe = 1;
    cpu_rw = 1; 
    #10;
    cpu_rw = 0;
    cpu_strobe = 0;
    #10;  
    
    cpu_strobe = 1;
    cpu_rw = 0;  
    #10;
    cpu_strobe = 0;
    
        
    $display("Test case 6: Cache Miss and Cache Write with Different Memory Delays");
    mem_ready = 0;  
    cpu_addr = 32'h00000018;
    cpu_dout = 32'h11223344; 
    cpu_strobe = 1;
    cpu_rw = 1;   
    uncached = 0; 
    #10;  
    cpu_strobe = 0; 
    mem_ready = 1;  
    #10;  
    cpu_addr = 32'h00000018; 
    cpu_strobe = 1;
    cpu_rw = 0;   
    #10;
    cpu_strobe = 0;

    $display("Test case 7: Uncached IO Port Access");
    cpu_addr = 32'hF0000000;
    cpu_dout = 32'hA5A5A5A5;
    cpu_strobe = 1;
    cpu_rw = 1;
    uncached = 1;
    #10;
    cpu_strobe = 0;
    #10;
    
    $display("Test case 8: Cache Read and Write with Randomized Addresses");
    cpu_addr = $random;
    cpu_dout = $random;
    cpu_strobe = 1;
    cpu_rw = 1;
    uncached = 0;
    #10;
    cpu_strobe = 0;
    #10;
        
    cpu_addr = $random;
    cpu_dout = $random;
    cpu_strobe = 1;
    cpu_rw = 0;
    uncached = 0;
    #10;
    cpu_strobe = 0;
    #10;
        
    $display("Test case 9: Cache Invalidations - Read Miss after Cache Invalidation");
    cpu_addr = 32'h00000020;
    cpu_dout = 32'hDEADBEAF;
    cpu_strobe = 1;
    cpu_rw = 1;
    uncached = 0;
    #10;
    cpu_strobe = 0;
    #10;

    cpu_addr = 32'h00000020;
    cpu_strobe = 1;
    cpu_rw = 0;
    mem_dout = 32'hBBBBBBBB;
    #10;
    cpu_strobe = 0;
    #10;
    
    $display("Test case 10: Boundary Address Tests");
    cpu_addr = 32'h00000000;
    cpu_strobe = 1;
    cpu_rw = 1;
    uncached = 0;
    #10;
    cpu_strobe = 0;
    #10;

    cpu_addr = 32'hFFFFFFFC;
    cpu_dout = 32'h22222222;
    cpu_strobe = 1;
    cpu_rw = 1;
    uncached = 0;
    #10;
    cpu_strobe = 0;
    #10;
        
    $display("Test case 11: Test Multiple Cache Misses and Hits in Sequence");
    cpu_addr = 32'h00000024;
    cpu_dout = 32'h77777777;
    cpu_strobe = 1;
    cpu_rw = 1;
    uncached = 0;
    #10;
    cpu_strobe = 0;
    #10;
    
    cpu_addr = 32'h00000028;
    cpu_dout = 32'h88888888;
    cpu_strobe = 1;
    cpu_rw = 1;
    uncached = 0;
    #10;
    cpu_strobe = 0;
    #10;
    cpu_addr = 32'h00000024;
    cpu_strobe = 1;
    cpu_rw = 0;
    #10;
    cpu_strobe = 0;
    #10;
    cpu_addr = 32'h00000028;
    cpu_strobe = 1;
    cpu_rw = 0;
    #10;
    cpu_strobe = 0;
    
    $display("Test case 12: Memory Read with Cache Miss and Delayed Memory Ready");
    cpu_addr = 32'h00000050;
    cpu_dout = 32'hAABBCCDD;
    cpu_strobe = 1;
    cpu_rw = 0;  
    uncached = 0;
    mem_dout = 32'h55555555;
    mem_ready = 0;  
    #10;
    cpu_strobe = 0;
    mem_ready = 1;  
    cpu_strobe = 1; 
    #10;
    cpu_strobe = 0;
    
    $finish;
  end

  
  initial begin
    $monitor("Time: %0t, clk: %b, rst_n: %b, cpu_addr: %h, cpu_data_out: %h, cpu_strobe: %b, cpu_rw: %b, uncached: %b, mem_dout: %h, mem_ready: %b, cpu_din: %h, mem_din: %h, cpu_ready: %b, mem_strobe: %b, mem_rw: %b, mem_addr: %h, cache_hit: %b , cache_miss: %b,d_data_dout : %b", 
             $time, clk, rst_n, cpu_addr, cpu_dout, cpu_strobe, cpu_rw, uncached, mem_dout, mem_ready, cpu_din, mem_din, cpu_ready, mem_strobe, mem_rw, mem_addr, cache_hit, cache_miss,d_data_dout);
  end

endmodule