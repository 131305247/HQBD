module tb_brent_kung_adder;

    
    logic [31:0] a;
    logic [31:0] b;
    logic carry_in;
    logic [31:0] sum;
    logic carry_out;
    logic [31:0] start_time;
    logic [31:0] end_time; 
    
    brent_kung_adder uut (
        .a(a),
        .b(b),
        .carry_in(carry_in),
        .sum(sum),
        .carry_out(carry_out)
    );

    task measure_latency(input [31:0] start, input [31:0] end_time);
        begin
            $display("Latency = %t time units", end_time - start);
        end
    endtask

    
    initial begin
        
        a = 32'b0;
        b = 32'b0;
        carry_in = 0;

        start_time = $time;  
        #10;
        a = 32'b00000000000000000000000000000000;  
        b = 32'b00000000000000000000000000000000;  
        carry_in = 0;      
        #10;
        end_time = $time;  
        measure_latency(start_time, end_time);  
        $display("Test Case 1: a = %h, b = %h, carry_in = %b, expected_sum = %h, expected_carry_out = %b , actual_sum = %h , actual_carry_out = %b", a, b, carry_in, sum, carry_out,sum,carry_out);

        
        start_time = $time;  
        #10;
        a = 32'h7FFFFFFF;  
        b = 32'h7FFFFFFF;  
        carry_in = 0;      
        #10;
        end_time = $time;  
        measure_latency(start_time, end_time);  
        $display("Test Case 2: a = %h, b = %h, carry_in = %b, expected_sum = %h, expected_carry_out = %b , actual_sum = %h , actual_carry_out = %b", a, b, carry_in, sum, carry_out,sum,carry_out);

        
        start_time = $time;  
        #10;
        a = 32'h80000000;  
        b = 32'h80000000;  
        carry_in = 0;      
        #10;
        end_time = $time;  
        measure_latency(start_time, end_time);  
        $display("Test Case 3: a = %h, b = %h, carry_in = %b, expected_sum = %h, expected_carry_out = %b , actual_sum = %h , actual_carry_out = %b", a, b, carry_in, sum, carry_out,sum,carry_out);

        
        start_time = $time;  
        #10;
        a = 32'h0000FFFF;  
        b = 32'hFFFF0000;  
        carry_in = 0;      
        #10;
        end_time = $time;  
        measure_latency(start_time, end_time);  
        $display("Test Case 4: a = %h, b = %h, carry_in = %b, expected_sum = %h, expected_carry_out = %b , actual_sum = %h , actual_carry_out = %b", a, b, carry_in, sum, carry_out,sum,carry_out);

        
        start_time = $time;  
        #10;
        a = 32'hFFFFFFFF;  
        b = 32'hFFFFFFFF;  
        carry_in = 1;      
        #10;
        end_time = $time;  
        measure_latency(start_time, end_time);  
        $display("Test Case 5: a = %h, b = %h, carry_in = %b, expected_sum = %h, expected_carry_out = %b , actual_sum = %h , actual_carry_out = %b", a, b, carry_in, sum, carry_out,sum,carry_out);

        
        start_time = $time;  
        #10;
        a = 32'h55555555;  
        b = 32'hAAAAAAAA;  
        carry_in = 0;      
        #10;
        end_time = $time;  
        measure_latency(start_time, end_time);  
        $display("Test Case 6: a = %h, b = %h, carry_in = %b, expected_sum = %h, expected_carry_out = %b , actual_sum = %h , actual_carry_out = %b", a, b, carry_in, sum, carry_out,sum,carry_out);

        
        start_time = $time;  
        #10;
        a = 32'hA1B2C3D4;  
        b = 32'h4D3C2B1A;  
        carry_in = 1;      
        #10;
        end_time = $time;  
        measure_latency(start_time, end_time);  
        $display("Test Case 7: a = %h, b = %h, carry_in = %b, expected_sum = %h, expected_carry_out = %b , actual_sum = %h , actual_carry_out = %b", a, b, carry_in, sum, carry_out,sum,carry_out);

        
        start_time = $time;  
        #10;
        a = 32'hF0F0F0F0;  
        b = 32'h0F0F0F0F;  
        carry_in = 0;      
        #10;
        end_time = $time;  
        measure_latency(start_time, end_time);  
        $display("Test Case 8: a = %h, b = %h, carry_in = %b, expected_sum = %h, expected_carry_out = %b , actual_sum = %h , actual_carry_out = %b", a, b, carry_in, sum, carry_out,sum,carry_out);

        
        start_time = $time;  
        #10;
        a = 32'h12345678;  
        b = 32'h87654321;  
        carry_in = 1;      
        #10;
        end_time = $time;  
        measure_latency(start_time, end_time);  
        $display("Test Case 9: a = %h, b = %h, carry_in = %b, expected_sum = %h, expected_carry_out = %b , actual_sum = %h , actual_carry_out = %b", a, b, carry_in, sum, carry_out,sum,carry_out);

        
        start_time = $time;  
        #10;
        a = 32'hDEADBEEF;  
        b = 32'hC0FFEE00;  
        carry_in = 0;      
        #10;
        end_time = $time;  
        measure_latency(start_time, end_time);  
        $display("Test Case 10: a = %h, b = %h, carry_in = %b, expected_sum = %h, expected_carry_out = %b , actual_sum = %h , actual_carry_out = %b", a, b, carry_in, sum, carry_out,sum,carry_out);
        
        
        start_time = $time;
        #10;
        a = 32'h11111111;  
        b = 32'h22222222;  
        carry_in = 1;     
        #10;
        end_time = $time;
        measure_latency(start_time, end_time);
        $display("Test Case 11: a = %h, b = %h, carry_in = %b, expected_sum = %h, expected_carry_out = %b , actual_sum = %h , actual_carry_out = %b", a, b, carry_in, sum, carry_out,sum,carry_out);

        
        start_time = $time;
        #10;
        a = 32'h00000001;  
        b = 32'h00000001;  
        carry_in = 1;     
        #10;
        end_time = $time;
        measure_latency(start_time, end_time);
        $display("Test Case 12: a = %h, b = %h, carry_in = %b, expected_sum = %h, expected_carry_out = %b , actual_sum = %h , actual_carry_out = %b", a, b, carry_in, sum, carry_out,sum,carry_out);
        $finish;
        
    end

endmodule