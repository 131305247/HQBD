
`timescale 1ns/1ps

module sipo_top_tb;

    // Parameters
    parameter DATA_WIDTH = 16;
    parameter SHIFT_DIRECTION = 0;
    parameter CODE_WIDTH = DATA_WIDTH + $clog2(DATA_WIDTH + 1);

    // Testbench signals
    reg clk;
    reg reset_n;
    reg serial_in;
    reg shift_en;
    reg [CODE_WIDTH-1:0] received;
    wire done;
    wire [DATA_WIDTH-1:0] data_out;
    wire [CODE_WIDTH-1:0] encoded;
    wire error_detected;
    wire error_corrected;

    integer i;
    integer random_bit_position;
    reg [DATA_WIDTH-1:0] sin;

    sipo_top #(
        .DATA_WIDTH(DATA_WIDTH),
        .SHIFT_DIRECTION(SHIFT_DIRECTION),
        .CODE_WIDTH(CODE_WIDTH)
    ) uut_sipo_top (
        .clk(clk),
        .reset_n(reset_n),
        .serial_in(serial_in),
        .shift_en(shift_en),
        .received(received),
        .done(done),
        .data_out(data_out),
        .encoded(encoded),
        .error_detected(error_detected),
        .error_corrected(error_corrected)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    task initialize_signals;
        begin
        @(posedge clk);
            reset_n      <= 1'b0;
            serial_in    <= 1'b0;
            shift_en     <= 1'b0;
            received     <= 1'b0;
        end
    endtask

    task reset_dut;
        begin
            @(negedge clk);
            reset_n <= 1'b1;
        end
    endtask

    task shift_serial_data_no_error;
        begin
        @(posedge clk);
            shift_en = 1;
            sin = $urandom_range(DATA_WIDTH,(2**DATA_WIDTH)-1); 
            for (i = 0; i < DATA_WIDTH; i = i + 1) begin
                serial_in = sin[i];
                //serial_in = $urandom_range(0, 1); 
                @(posedge clk);
            end
            shift_en = 0;
            wait(uut_sipo_top.done);
            //calculate_expected_out(sin, expected_parallel_out);
            @(posedge clk);
            $display("=================================================================================================================");
            $display("=============================================NORMAL TRANSACTION==================================================");
            $display("=================================================================================================================");
            $display("%t sin = %h,expected_parallel_out = %h, parallel_out = %h, SHIFT_DIRECTION = %h", $time,sin,expected_parallel_out,uut_sipo_top.uut_sipo.parallel_out,SHIFT_DIRECTION);
            received = encoded;
            //random_bit_position = {$urandom_range(0,DATA_WIDTH)};
            //received[random_bit_position] = ~received[random_bit_position];
            //correct_ecc(received,expected_data_out,expected_corrected_ecc,expected_error_detected,expected_error_position);
            $display("%t ACTUAL:: data_in = %h,encoded_ecc = %h,received_ecc = %h", $time,uut_sipo_top.uut_onebit_ecc1.data_in,encoded,received);
            $display("%t data_out = %h,error_detected = %b,error_corrected = %b",$time,data_out,error_detected,error_corrected);
            @(posedge clk);
        end
    endtask



    

    initial begin
        initialize_signals();
        reset_dut();
        repeat(1000) begin
            shift_serial_data_no_error();
            @(posedge clk);

        end
        #3500;
        $finish;
    end

    initial begin
    $dumpfile("sipo_top_tb.vcd");
    $dumpvars(0,sipo_top_tb);
    end
endmodule