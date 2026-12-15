module conv3x3 (
    input logic          clk,               // Clock signal
    input logic          rst_n,             // Reset signal, active low
    input logic  [7:0]   image_data0,       // Individual pixel data inputs (8-bit each)
    input logic  [7:0]   image_data1,
    input logic  [7:0]   image_data2,
    input logic  [7:0]   image_data3,
    input logic  [7:0]   image_data4,
    input logic  [7:0]   image_data5,
    input logic  [7:0]   image_data6,
    input logic  [7:0]   image_data7,
    input logic  [7:0]   image_data8,
    input logic  [7:0]   kernel0,           // Individual kernel inputs (8-bit each)
    input logic  [7:0]   kernel1,
    input logic  [7:0]   kernel2,
    input logic  [7:0]   kernel3,
    input logic  [7:0]   kernel4,
    input logic  [7:0]   kernel5,
    input logic  [7:0]   kernel6,
    input logic  [7:0]   kernel7,
    input logic  [7:0]   kernel8,
    output logic [15:0]  convolved_data     // 16-bit convolved output
);

    logic [15:0] mult_result [0:8];
    logic [19:0] sum_result;         // Stores the sum of the products
    logic [15:0] normalized_result;  // Stores the normalized result

    always_comb begin
        // Compute element-wise multiplication
        `ifndef BUG_0
        mult_result[0] = image_data0 * kernel0;
        mult_result[1] = image_data1 * kernel1;
        mult_result[2] = image_data2 * kernel2;
        mult_result[3] = image_data3 * kernel3;
        mult_result[4] = image_data4 * kernel4;
        mult_result[5] = image_data5 * kernel5;
        mult_result[6] = image_data6 * kernel6;
        mult_result[7] = image_data7 * kernel7;
        mult_result[8] = image_data8 * kernel8;
        `else
        // BUG: Using XOR instead of multiplication
        mult_result[0] = image_data0 ^ kernel0;
        mult_result[1] = image_data1 ^ kernel1;
        mult_result[2] = image_data2 ^ kernel2;
        mult_result[3] = image_data3 ^ kernel3;
        mult_result[4] = image_data4 ^ kernel4;
        mult_result[5] = image_data5 ^ kernel5;
        mult_result[6] = image_data6 ^ kernel6;
        mult_result[7] = image_data7 ^ kernel7;
        mult_result[8] = image_data8 ^ kernel8;
        `endif

        // Compute summation of all multiplied values
        `ifndef BUG_1
        sum_result = mult_result[0] + mult_result[1] + mult_result[2] +
                     mult_result[3] + mult_result[4] + mult_result[5] +
                     mult_result[6] + mult_result[7] + mult_result[8];
        `else
        // BUG: Incorrect summation (subtracting some terms)
        sum_result = mult_result[0] + mult_result[1] - mult_result[2] +
                     mult_result[3] + mult_result[4] - mult_result[5] +
                     mult_result[6] + mult_result[7] - mult_result[8];
        `endif
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            `ifndef BUG_2
            convolved_data <= 16'd0;
            normalized_result <= 16'd0;
            `else
            // BUG: Incorrect reset value
            convolved_data <= 16'd255;
            normalized_result <= 16'd255;
            `endif
        end else begin
            `ifndef BUG_3
            normalized_result <= sum_result / 9;
            convolved_data <= normalized_result;
            `else
            // BUG: Incorrect normalization divisor (dividing by 8 instead of 9)
            normalized_result <= sum_result / 8;
            convolved_data <= normalized_result;
            `endif
        end
    end
endmodule
