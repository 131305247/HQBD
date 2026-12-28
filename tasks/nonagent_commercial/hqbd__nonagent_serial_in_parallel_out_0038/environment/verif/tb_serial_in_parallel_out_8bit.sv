`timescale 1ns/1ps

module sipo_top_tb;

    // Parameters
    parameter DATA_WIDTH = 16;
    parameter SHIFT_DIRECTION = 1;
    parameter CODE_WIDTH = DATA_WIDTH + $clog2(DATA_WIDTH + 1);
    parameter CRC_WIDTH = ((DATA_WIDTH)/2);                       
    parameter POLY = 8'b10101010;

    // Testbench signals
    reg clk;
    reg reset_n;
    reg serial_in;
    reg shift_en;
    reg [CODE_WIDTH-1:0] received;
    reg [CRC_WIDTH-1:0] received_crc;
    wire done;
    wire [DATA_WIDTH-1:0] data_out;
    wire [CODE_WIDTH-1:0] encoded;
    wire error_detected;
    wire error_corrected;
    wire [CRC_WIDTH-1:0] crc_out;
    wire crc_error;

    integer i;
    integer random_bit_position;
    reg [DATA_WIDTH-1:0] sin;

    sipo_top #(
        .DATA_WIDTH(DATA_WIDTH),
        .SHIFT_DIRECTION(SHIFT_DIRECTION),
        .CODE_WIDTH(CODE_WIDTH)
    ) dut (
        .clk(clk),
        .reset_n(reset_n),
        .serial_in(serial_in),
        .shift_en(shift_en),
        .received(received),
        .done(done),
        .data_out(data_out),
        .encoded(encoded),
        .error_detected(error_detected),
        .error_corrected(error_corrected),
        .crc_out(crc_out),
        .received_crc(received_crc),
        .crc_error(crc_error)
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
            received_crc <= {CRC_WIDTH{1'b0}};
        end
    endtask

    task reset_dut;
        begin
            @(negedge clk);
            reset_n <= 1'b1;
        end
    endtask

    task shift_serial_data;
        begin
        @(posedge clk);
            shift_en = 1;
            sin = $urandom_range(0,100); 
            for (i = 0; i < DATA_WIDTH; i = i + 1) begin
                serial_in = sin[i];
                //serial_in = $urandom_range(0, 1); 
                @(posedge clk);
            end
            shift_en = 0;
            wait(dut.done);
            @(posedge clk);
            $display("%t shift_en = %b,parallel_out = %h", $time,shift_en,dut.uut_sipo.parallel_out);
            received = encoded;
            random_bit_position = {$urandom_range(0,DATA_WIDTH)};
            received[random_bit_position] = ~received[random_bit_position];
            $display("%t data_in = %h,encoded_ecc = %h,received_ecc = %h", $time,dut.uut_onebit_ecc1.data_in,encoded,received);
            received_crc = expected_crc_out;
            @(posedge clk);
            $display("%t data_out = %h",$time,data_out);
            $display("%t got_crc_out = %h,crc_error = %b",$time,crc_out,crc_error);
            $display("--------------------------------------------------------------------------------------------------------");
        end
    endtask


    

    initial begin
        initialize_signals();
        reset_dut();
        repeat(10) begin
            shift_serial_data();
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