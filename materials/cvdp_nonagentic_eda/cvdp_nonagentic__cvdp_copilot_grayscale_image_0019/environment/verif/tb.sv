module tb_conv3x3;

    // Clock and reset
    logic clk;
    logic rst_n;

    // UUT inputs
    logic [7:0] image_data[8:0];
    logic [7:0] kernel[8:0];

    // UUT output
    logic [15:0] convolved_data;

    // Clock generation (10ns period)
    always #5 clk = ~clk;

    // Instantiate the UUT
    conv3x3 uut (
        .clk(clk),
        .rst_n(rst_n),
        .image_data0(image_data[0]), .image_data1(image_data[1]), .image_data2(image_data[2]),
        .image_data3(image_data[3]), .image_data4(image_data[4]), .image_data5(image_data[5]),
        .image_data6(image_data[6]), .image_data7(image_data[7]), .image_data8(image_data[8]),
        .kernel0(kernel[0]), .kernel1(kernel[1]), .kernel2(kernel[2]),
        .kernel3(kernel[3]), .kernel4(kernel[4]), .kernel5(kernel[5]),
        .kernel6(kernel[6]), .kernel7(kernel[7]), .kernel8(kernel[8]),
        .convolved_data(convolved_data)
    );

    // Task to apply test cases
    task apply_stimulus(input logic [7:0] img [8:0], input logic [7:0] kern [8:0]);
        begin
            image_data = img;
            kernel = kern;

            #10; // Wait for output
            
            $display("Test Case: Image = %p, Kernel = %p, Output = %d",
                     img, kern, convolved_data);
        end
    endtask

    // Reset and test sequence
    initial begin
        clk = 0;
        rst_n = 0;
        $display("Starting Testbench...");

        #10 rst_n = 1;
        #5  rst_n = 0;
        #5  rst_n = 1;
        $display("Reset De-asserted");

        // Apply various test cases
        apply_stimulus('{0, 0, 0, 0, 0, 0, 0, 0, 0}, '{0, 0, 0, 0, 0, 0, 0, 0, 0});
        $display("Test 1 completed.");
        apply_stimulus('{255, 255, 255, 255, 255, 255, 255, 255, 255}, '{255, 255, 255, 255, 255, 255, 255, 255, 255});
        $display("Test 2 completed.");
        apply_stimulus('{255, 255, 255, 255, 255, 255, 255, 255, 255}, '{-1, -1, -1, -1, 8, -1, -1, -1, -1});
        $display("Test 3 completed.");
        apply_stimulus('{255, 0, 255, 0, 255, 0, 255, 0, 255}, '{255, 0, 255, 0, 255, 0, 255, 0, 255});
        $display("Test 4 completed.");

        apply_stimulus('{0, 0, 0, 0, 0, 0, 0, 0, 8}, '{0, 0, 0, 0, 1, 0, 0, 0, 0});
        $display("Test 5 completed.");
        apply_stimulus('{0, 0, 0, 0, 0, 0, 0, 0, 9}, '{0, 0, 0, 0, 1, 0, 0, 0, 0});
        $display("Test 6 completed.");
        apply_stimulus('{0, 0, 0, 0, 0, 0, 0, 0, 17}, '{0, 0, 0, 0, 1, 0, 0, 0, 0});
        $display("Test 7 completed.");

        image_data[0] = 100; kernel[0] = 100;
        #5;  
        rst_n = 0;  
        #10;
        rst_n = 1;
        #20;
        $display("Test 8 completed.");

        apply_stimulus('{128, 128, 128, 128, 128, 128, 128, 128, 128},
                       '{128, 128, 128, 128, 128, 128, 128, 128, 128});
        $display("Test 9 completed.");

        // Randomized Testing (600 iterations)
        repeat (600) begin
            logic [7:0] img_data[9];
            logic [7:0] kern_data[9];

            foreach (img_data[i]) img_data[i] = $urandom_range(0, 255);
            foreach (kern_data[i]) kern_data[i] = $urandom_range(0, 255);

            apply_stimulus(img_data, kern_data);
        end
        $display("Randomized testing completed.");

        $display("Testbench Complete");
        $finish;
    end

endmodule