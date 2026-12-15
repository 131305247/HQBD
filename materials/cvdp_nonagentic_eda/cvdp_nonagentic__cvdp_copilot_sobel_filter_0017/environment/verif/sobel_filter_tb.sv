module sobel_filter_tb;
    logic       clk;
    logic       rst_n;
    logic [7:0] pixel_in;
    logic       valid_in;
    logic [7:0] edge_out;
    logic       valid_out;

    logic [71:0] input_array;
    int i, j;

    sobel_filter dut (
        .clk       (clk),
        .rst_n     (rst_n),
        .pixel_in  (pixel_in),
        .valid_in  (valid_in),
        .edge_out  (edge_out),
        .valid_out (valid_out)
    );

    always #5 clk = ~clk; 

    initial begin
        clk = 1;
        rst_n = 0;
        pixel_in = 8'd0;
        valid_in = 0;

        $dumpfile("test.vcd"); 
        $dumpvars(0, sobel_filter_tb);    

        @(posedge clk);
        rst_n = 1; 
        repeat(2) @(posedge clk);

        send_pixels({8'd100, 8'd50,  8'd200, 
                     8'd150, 8'd120, 8'd180, 
                     8'd90,  8'd110, 8'd170});

        send_pixels({8'd10, 8'd255, 8'd10, 
                     8'd10, 8'd255, 8'd10, 
                     8'd10, 8'd255, 8'd10});

        send_pixels({8'd128, 8'd128, 8'd128, 
                     8'd128, 8'd128, 8'd128, 
                     8'd128, 8'd128, 8'd128});

         @(posedge clk);
        rst_n = 0; 
        valid_in = 0;
        
        repeat(2) @(posedge clk);

        rst_n = 1; 

        send_pixels({$random, $random, $random, 
                     $random, $random, $random, 
                     $random, $random, $random});

        send_pixels({8'd10, 8'd20,  8'd30, 
                     8'd20, 8'd255, 8'd40, 
                     8'd30, 8'd40,  8'd50});
      

        send_pixels({8'd0, 8'd255, 8'd255, 
                     8'd0, 8'd0,   8'd255, 
                     8'd0, 8'd0,   8'd0});

        send_pixels({8'd0, 8'd0,   8'd0, 
                     8'd0, 8'd255, 8'd0, 
                     8'd0, 8'd0,   8'd0});

        for (j = 0; j < 10; j++) begin
            for (i = 0; i < 9; i++) begin
                input_array[i*8 +: 8] = $urandom_range(0, 2**(8)-1);  
            end

            send_pixels(input_array);

        end

        repeat(2) @(posedge clk); 

        // Stimulate valid_in to 0 in middle of transfer!;
        for (i = 0; i < 9; i++) begin
            @(posedge clk);
            pixel_in = $urandom_range(0, 2**(8)-1); 
            if (i==4) begin 
                valid_in = 0;
            end else begin
                valid_in = 1;
            end
        end
        
        repeat(2) @(posedge clk); 

        $finish;
    end

    task send_pixels(input [71:0] pixels);
        integer i;
        for (i = 0; i < 9; i = i + 1) begin
            @(posedge clk);
            pixel_in = pixels[8 * (8 - i) +: 8]; 
            valid_in = 1;
        end
        @(posedge clk);
        pixel_in = 0;
        // Stimulate valid_in is either set to 0 for new set of inputs or set to 1 throughout
        valid_in = $urandom_range(0, 1);
    endtask

endmodule