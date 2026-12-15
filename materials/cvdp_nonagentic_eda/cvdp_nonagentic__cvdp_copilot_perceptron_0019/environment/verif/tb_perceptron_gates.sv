`timescale 1ns/1ps

module tb_perceptron_gates;

    logic clk;
    logic rst_n;

    logic signed [3:0] x1;
    logic signed [3:0] x2;
    logic learning_rate;
    logic signed [3:0] threshold;
    logic [1:0] gate_select;

    logic signed [3:0] percep_w1;
    logic signed [3:0] percep_w2;
    logic signed [3:0] percep_bias;
    logic [3:0] present_addr;
    logic stop;
    logic [2:0] input_index;
    logic signed [3:0] y_in;
    logic signed [3:0] y;
    logic signed [3:0] prev_percep_wt_1;
    logic signed [3:0] prev_percep_wt_2;
    logic signed [3:0] prev_percep_bias;

    perceptron_gates dut (
        .clk(clk),
        .rst_n(rst_n),
        .x1(x1),
        .x2(x2),
        .learning_rate(learning_rate),
        .threshold(threshold),
        .gate_select(gate_select),
        .percep_w1(percep_w1),
        .percep_w2(percep_w2),
        .percep_bias(percep_bias),
        .present_addr(present_addr),
        .stop(stop),
        .input_index(input_index),
        .y_in(y_in),
        .y(y),
        .prev_percep_wt_1(prev_percep_wt_1),
        .prev_percep_wt_2(prev_percep_wt_2),
        .prev_percep_bias(prev_percep_bias)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        rst_n = 0;
        #10 rst_n = 1;
    end

    initial begin
        x1 = 0;
        x2 = 0;
        learning_rate = 1;
        threshold = 4'd0;
        gate_select = 2'b00;

        @(posedge rst_n);
        #10;

        gate_select = 2'b00;

        x1 = 4'd1; x2 = 4'd1; 
        #85;
        x1 = 4'd1; x2 = -4'd1;
        #90;
        x1 = -4'd1; x2 = 4'd1; 
        #100;
        x1 = -4'd1; x2 = -4'd1; 
        #100;
        x1 = 4'd1; x2 = 4'd1;
        #100;
        x1 = 4'd1; x2 = -4'd1;
        #100;
        x1 = -4'd1; x2 = 4'd1;
        #100;
        x1 = -4'd1; x2 = -4'd1; 
        #115;
       
        gate_select = 2'b01;
        x1 = 4'd1; x2 = 4'd1;
        #90;
        x1 = -4'd1; x2 = 4'd1;
        #95;
        x1 = 4'd1; x2 = -4'd1;
        #110;
        x1 = -4'd1; x2 = -4'd1;
        #100;
       
        gate_select = 2'b10;
        x1 = -4'd1; x2 = -4'd1;
        #90;
        x1 = -4'd1; x2 = 4'd1;
        #110;
        x1 = 4'd1; x2 = -4'd1;
        #100;
        x1 = 4'd1; x2 = 4'd1;
        #105;
       
        gate_select = 2'b11;
        x1 = -4'd1; x2 = -4'd1;
        #90;
        x1 = -4'd1; x2 = 4'd1;
        #100;
        x1 = 4'd1; x2 = -4'd1;
        #105;
        x1 = 4'd1; x2 = 4'd1;
        #95;
        x1 = -4'd1; x2 = -4'd1;
        #100;
        x1 = -4'd1; x2 = 4'd1;
        #100;
        x1 = 4'd1; x2 = -4'd1;
        #100;
        x1 = 4'd1; x2 = 4'd1;
        #100;
        $finish;
    end

    initial begin
        $monitor($time, " gate_select=%b, x1=%d, x2=%d, percep_w1=%d, percep_w2=%d, percep_bias=%d, present_addr=%b, stop = %b , input_index = %b,y_in = %b , y = %b , prev_percep_wt_1 = %d,prev_percep_wt_2 = %d , prev_percep_bias = %d",
                 gate_select, x1, x2, percep_w1, percep_w2, percep_bias, present_addr, stop, input_index, y_in, y, prev_percep_wt_1, prev_percep_wt_2, prev_percep_bias);
    end

endmodule
