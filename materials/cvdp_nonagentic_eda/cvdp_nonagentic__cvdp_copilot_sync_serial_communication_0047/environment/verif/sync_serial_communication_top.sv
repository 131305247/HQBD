
`timescale 1ns / 1ps

module sync_serial_communication_tb();
    // Declaration of registers and wires
    reg clk;                        // Clock signal
    reg reset_n;                    // Active-low reset signal
    reg [2:0] sel;                  // Selection signal
    reg [63:0] data_in;             // Data input signal
    wire done;                      // Done signal (output from DUT)
    wire [63:0] data_out;           // Data output signal
    wire parity_error;

    integer i;                      // Loop variable for tasks

    integer sel_value;
    integer range_value;
    integer data_in_rand;

    sync_serial_communication_tx_rx uut (
        .clk(clk),
        .reset_n(reset_n),
        .sel(sel),
        .data_in(data_in),
        .data_out(data_out),
        .done(done),
        .parity_error(parity_error)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    task initialization();
    begin
        @(posedge clk);
        data_in <= 64'd0;           
        sel     <= 3'b000;         
    end
    endtask

    task reset();
    begin
        reset_n = 1'b0;              
        @(posedge clk);
        initialization();            
        @(negedge clk);
        reset_n = 1'b1;              
    end
    endtask

    task drive_data(input integer sel_mode, input integer range, input integer data_in_val);
        integer i;
        begin
            @(posedge clk);
            case (sel_mode)
                1: begin
                    data_in = data_in_val[7:0];  
                end
                2: begin
                    data_in = data_in_val[15:0];  
                end
                3: begin
                    data_in = data_in_val[31:0];  
                end
                4: begin
                    data_in = data_in_val[63:0];  
                end
                default: begin
                    range_value = 8;
                    data_in_rand = 64'd0;
                end
            endcase
            data_in = data_in_val;  
            for (i = 0; i < range; i = i + 1) begin
                sel = sel_mode[2:0];     
                @(posedge clk);
            end
            
            wait(done);
            @(posedge clk);
            $display("%t DRIVE_DATA:: sel = %h, data_in = %h, data_out = %h, done = %b,parity_error = %b", $time, sel, data_in, data_out, done,parity_error);
            $display("=====================================================================================================================================");
        end
    endtask

    initial begin
        reset_n = 1'b0;
        data_in = 64'd0;
        reset();
        repeat(1000) begin  
            sel_value = $urandom_range(1,4);  
            case (sel_value)
                1: begin
                    range_value = 8;
                    data_in_rand = $urandom_range(0,127);
                end
                2: begin
                    range_value = 16;
                    data_in_rand = $urandom_range(0,(2**16)-1);
                end
                3: begin
                    range_value = 32;
                    data_in_rand = {$urandom_range(0,(2**31)-1)};
                end
                4: begin
                    range_value = 64;
                    data_in_rand = {$urandom_range(0,(2**64)-1)};
                end
                default: begin
                    range_value = 8;
                    data_in_rand = 64'd0;
                end
            endcase
            drive_data(sel_value, range_value, data_in_rand);
            reset();
        end
        #100;
        $finish;
    end

    initial begin
        $dumpfile("sync_serial_communication_tb.vcd");
        $dumpvars(0, sync_serial_communication_tb);
    end

endmodule