module tb_apb_controller;
  logic tb_clk, tb_reset_n;
  logic tb_select_a_i, tb_select_b_i, tb_select_c_i;
  logic [31:0] tb_addr_a_i, tb_addr_b_i, tb_addr_c_i;
  logic [31:0] tb_data_a_i, tb_data_b_i, tb_data_c_i;
  logic tb_apb_pready_i;
  logic tb_apb_psel_o, tb_apb_penable_o, tb_apb_pwrite_o;
  logic [31:0] tb_apb_paddr_o;
  logic [31:0] tb_apb_pwdata_o;
  int count;
  int count_idle;
  
  apb_controller dut (
    .clk           (tb_clk),
    .reset_n       (tb_reset_n),
    .select_a_i    (tb_select_a_i),
    .select_b_i    (tb_select_b_i),
    .select_c_i    (tb_select_c_i),
    .addr_a_i      (tb_addr_a_i),
    .data_a_i      (tb_data_a_i),
    .addr_b_i      (tb_addr_b_i),
    .data_b_i      (tb_data_b_i),
    .addr_c_i      (tb_addr_c_i),
    .data_c_i      (tb_data_c_i),
    .apb_psel_o    (tb_apb_psel_o),
    .apb_penable_o (tb_apb_penable_o),
    .apb_paddr_o   (tb_apb_paddr_o),
    .apb_pwrite_o  (tb_apb_pwrite_o),
    .apb_pwdata_o  (tb_apb_pwdata_o),
    .apb_pready_i  (tb_apb_pready_i)
  );

  initial begin
    tb_clk = 1;
    forever #5 tb_clk = ~tb_clk; 
  end

  task init;
    begin
      tb_select_a_i   = 'h0;
      tb_select_b_i   = 'h0;
      tb_select_c_i   = 'h0;
      tb_addr_a_i     = 'h0;
      tb_data_a_i     = 'h0;
      tb_addr_b_i     = 'h0;
      tb_data_b_i     = 'h0;
      tb_addr_c_i     = 'h0;
      tb_data_c_i     = 'h0;
      tb_apb_pready_i = 'h0;
    end
  endtask
  
  task reset_dut;
    begin
      tb_reset_n = 0;
      @(posedge tb_clk);
      tb_reset_n = 1;
    end
  endtask

  task wait_apb;
    begin
      wait (tb_apb_psel_o == 1'b1 && tb_apb_pwrite_o == 1'b1);
      @(posedge tb_clk);
      wait (tb_apb_penable_o == 1'b1);    
      count = $urandom_range(0, 16); 
      repeat (count) @(posedge tb_clk);  
      tb_apb_pready_i <= 1'b1;    
      @(posedge tb_clk);
      tb_apb_pready_i <= 1'b0;       
      @(posedge tb_clk);         
    end
  endtask


  task multi_event_task(
      input logic          event_a,
      input logic          event_b,
      input logic          event_c,
      input logic  [31:0]  addr_a,
      input logic  [31:0]  data_a,
      input logic  [31:0]  addr_b,
      input logic  [31:0]  data_b,
      input logic  [31:0]  addr_c,
      input logic  [31:0]  data_c,
      input logic select_event
  );
    integer num_events;
    integer j;
    int rand_idx, rand_event;
  
    begin
      num_events = (event_a ? 1 : 0) + (event_b ? 1 : 0) + (event_c ? 1 : 0);

      // when a new event is triggered in middle when queue is not empty, num_events increases by 1
      if (select_event) begin
        rand_event = $urandom_range(0, num_events-1);
        rand_idx = $urandom_range(0, 2);
        // To avoid triggering the event at the same time when the event is to be processed
        if (rand_idx < rand_event+1) begin
          $display("Retriggering an event after it's previous transaction is complete, \
                  rand_event:%d, rand_id:%d , num_events:%d", rand_event, rand_idx, num_events);
          num_events += 1;
        end else begin
          select_event = 0;
        end
      end

      if (num_events == 0) return;

      @(posedge tb_clk);
      tb_select_a_i <= event_a;
      tb_select_b_i <= event_b;
      tb_select_c_i <= event_c;
      @(posedge tb_clk);
      tb_select_a_i <= 1'b0;
      tb_select_b_i <= 1'b0;
      tb_select_c_i <= 1'b0;
      tb_addr_a_i   <= event_a ? addr_a : 32'h0;
      tb_data_a_i   <= event_a ? data_a : 32'h0;
      tb_addr_b_i   <= event_b ? addr_b : 32'h0;
      tb_data_b_i   <= event_b ? data_b : 32'h0;
      tb_addr_c_i   <= event_c ? addr_c : 32'h0;
      tb_data_c_i   <= event_c ? data_c : 32'h0;
      for (integer j = 0; j < num_events; j++) begin
        wait_apb(); 
        if (select_event && rand_event == j) begin
          // Trigger after one clock cycle to obey input trigger constraint
          @(posedge tb_clk);
          fork 
            
            begin
            
              case (rand_idx)
                0: begin
                  tb_select_a_i <= 1'b1; 
                  @(posedge tb_clk);
                  tb_select_a_i <= 1'b0;       
                end
                1: begin
                  tb_select_b_i <= 1'b1; 
                  @(posedge tb_clk);
                  tb_select_b_i <= 1'b0;           
                end
                2: begin
                  tb_select_c_i <= 1'b1;   
                  @(posedge tb_clk);
                  tb_select_c_i <= 1'b0;          
                end
              endcase
            end

          join_none
        end
      end       
      repeat (10) @(posedge tb_clk);
    end
  endtask

  task generate_inputs(input integer num_tests);
    integer i;
    logic [31:0] rand_addr_a, rand_data_a, rand_addr_b, rand_data_b, rand_addr_c, rand_data_c;
    logic rand_sel_a, rand_sel_b, rand_sel_c;
    begin
      for (i = 0; i < num_tests; i = i + 1) begin
        rand_sel_a  = $random % 2; 
        rand_sel_b  = $random % 2; 
        rand_sel_c  = $random % 2;        
        rand_addr_a = $random;
        rand_data_a = $random;
        rand_addr_b = $random;
        rand_data_b = $random;
        rand_addr_c = $random;
        rand_data_c = $random;
        $display("Trigger A:%d, B:%d , C:%d", rand_sel_a, rand_sel_b, rand_sel_c);
        multi_event_task(rand_sel_a, rand_sel_b, rand_sel_c, rand_addr_a, rand_data_a, rand_addr_b, rand_data_b, rand_addr_c, rand_data_c, 0);
      end
    end
  endtask  

  task test_trigger_input_queue_not_empty();
    logic [31:0] rand_addr_a, rand_data_a, rand_addr_b, rand_data_b, rand_addr_c, rand_data_c;
    logic rand_sel_a, rand_sel_b, rand_sel_c;
    begin
      // Test for events to be triggered in middle when the queue is not empty
      repeat(3) begin
        rand_sel_a  = 1;
        rand_sel_b  = 1;
        rand_sel_c  = 1;        
        rand_addr_a = $random;
        rand_data_a = $random;
        rand_addr_b = $random;
        rand_data_b = $random;
        rand_addr_c = $random;
        rand_data_c = $random;
        $display("Trigger A:%d, B:%d , C:%d", rand_sel_a, rand_sel_b, rand_sel_c);
        multi_event_task(rand_sel_a, rand_sel_b, rand_sel_c, rand_addr_a, rand_data_a, rand_addr_b, rand_data_b, rand_addr_c, rand_data_c, 1);
      end
    end
  endtask 

  initial begin
    init();
    reset_dut();
    @(posedge tb_clk);
    generate_inputs(10); 
   
    reset_dut();
    @(posedge tb_clk);
    test_trigger_input_queue_not_empty();

    repeat(5) @(posedge tb_clk);
    generate_inputs(5); 
    
    $finish();
  end

  initial begin
    $dumpfile("test.vcd");
    $dumpvars(0, tb_apb_controller);
  end
endmodule