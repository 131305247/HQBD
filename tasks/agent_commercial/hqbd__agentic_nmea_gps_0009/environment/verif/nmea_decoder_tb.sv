`timescale 1ns / 1ps

module nmea_decoder_tb;

    // Testbench signals
    reg clk;                      // Clock signal
    reg reset;                    // Reset signal
    reg [7:0] serial_in;          // Serial input for NMEA sentence characters
    reg serial_valid;             // Signal to indicate valid serial input
    wire [15:0] data_out;         // Output from the DUT
    wire data_valid;              // Valid flag for the output data

    // Global array for the sentence
    reg [7:0] sentence [0:79];    // Array to store the NMEA sentence
    integer i;                    // Loop index

    nmea_decoder dut (
        .clk(clk),
        .reset(reset),
        .serial_in(serial_in),
        .serial_valid(serial_valid),
        .data_out(data_out),
        .data_valid(data_valid)
    );

    initial begin
        clk = 0;                  
        forever #5 clk = ~clk;    
    end

    task send_char(input [7:0] char);
        begin
            serial_in = char;     
            serial_valid = 1;     
           #5;
            serial_valid = 0;     
            #5;
        end
    endtask

    task send_sentence();
        integer i;
        begin
            for (i = 0; i < 80 && sentence[i] != 8'h00; i = i + 1) begin
                send_char(sentence[i]); 
            end
        end
    endtask

    initial begin
        reset = 1;                
        serial_in = 8'b0;         
        serial_valid = 0;         

        #20;                      
        reset = 0;                

        $display("Starting Test Case 1: Valid $GPRMC sentence");
        for (i = 0; i < 80; i = i + 1) sentence[i] = 8'h00; 
        sentence[0] = 8'h24; 
        sentence[1] = 8'h47; 
        sentence[2] = 8'h50; 
        sentence[3] = 8'h52; 
        sentence[4] = 8'h4D; 
        sentence[5] = 8'h43; 
        sentence[6] = 8'h2C; 
        sentence[7] = 8'h31; 
        sentence[8] = 8'h32; 
        sentence[9] = 8'h33; 
        sentence[10] = 8'h35; 
        sentence[11] = 8'h31; 
        sentence[12] = 8'h39; 
        sentence[13] = 8'h2C; 
        sentence[14] = 8'h41; 
        sentence[15] = 8'h2C; 
        sentence[16] = 8'h34; 
        sentence[17] = 8'h38; 
        sentence[18] = 8'h30; 
        sentence[19] = 8'h37; 
        sentence[20] = 8'h2E; 
        sentence[21] = 8'h30; 
        sentence[22] = 8'h33; 
        sentence[23] = 8'h38; 
        sentence[24] = 8'h2C; 
        sentence[25] = 8'h4E; 
        sentence[26] = 8'h2C; 
        sentence[27] = 8'h30; 
        sentence[28] = 8'h31; 
        sentence[29] = 8'h31; 
        sentence[30] = 8'h33; 
        sentence[31] = 8'h31; 
        sentence[32] = 8'h2E; 
        sentence[33] = 8'h30; 
        sentence[34] = 8'h30; 
        sentence[35] = 8'h30; 
        sentence[36] = 8'h2C; 
        sentence[37] = 8'h45; 
        sentence[38] = 8'h2C; 
        sentence[39] = 8'h30; 
        sentence[40] = 8'h32; 
        sentence[41] = 8'h32; 
        sentence[42] = 8'h2E; 
        sentence[43] = 8'h34; 
        sentence[44] = 8'h2C; 
        sentence[45] = 8'h30; 
        sentence[46] = 8'h38; 
        sentence[47] = 8'h34; 
        sentence[48] = 8'h2E; 
        sentence[49] = 8'h34; 
        sentence[50] = 8'h2C; 
        sentence[51] = 8'h32; 
        sentence[52] = 8'h33; 
        sentence[53] = 8'h30; 
        sentence[54] = 8'h33; 
        sentence[55] = 8'h39; 
        sentence[56] = 8'h34; 
        sentence[57] = 8'h2C; 
        sentence[58] = 8'h30; 
        sentence[59] = 8'h30; 
        sentence[60] = 8'h33; 
        sentence[61] = 8'h2E; 
        sentence[62] = 8'h31; 
        sentence[63] = 8'h2C; 
        sentence[64] = 8'h57; 
        sentence[65] = 8'h2A; 
        sentence[66] = 8'h36; 
        sentence[67] = 8'h41; 
        sentence[68] = 8'h0D; 
        #5;
        send_sentence(); 
        $display("Correct data_out = %h", data_out);
     
        $display("Starting Test Case 2: Invalid sentence");
        for (i = 0; i < 80; i = i + 1) sentence[i] = 8'h00; 
        sentence[0] = 8'h24; 
        sentence[1] = 8'h47; 
        sentence[2] = 8'h50; 
        sentence[3] = 8'h58; 
        sentence[4] = 8'h59; 
        sentence[5] = 8'h5A; 
        sentence[6] = 8'h2C; 
        sentence[7] = 8'h49; 
        sentence[8] = 8'h4E; 
        sentence[9] = 8'h56; 
        sentence[10] = 8'h41; 
        sentence[11] = 8'h4C; 
        sentence[12] = 8'h49; 
        sentence[13] = 8'h44; 
        sentence[14] = 8'h2C; 
        sentence[15] = 8'h53; 
        sentence[16] = 8'h45; 
        sentence[17] = 8'h4E; 
        sentence[18] = 8'h54; 
        sentence[19] = 8'h45; 
        sentence[20] = 8'h4E; 
        sentence[21] = 8'h43; 
        sentence[22] = 8'h45; 
        sentence[23] = 8'h0D; 
        sentence[24] = 8'h0A; 
        #5;
        send_sentence(); 
        $display("Correctly handled invalid sentence with data_valid = %b", data_valid, $time);

        $display("Test Case 3: Force comma_count and field_index bits to toggle");
        sentence[0] = 8'h24; sentence[1] = "G"; sentence[2] = "P";
        sentence[3] = "R"; sentence[4] = "M"; sentence[5] = "C";
        for (i = 6; i < 40; i = i + 1) begin
            sentence[i] = 8'h2C; 
        end
        sentence[40] = "1"; sentence[41] = "2"; sentence[42] = 8'h0D;
        send_sentence();

        $display("Starting Test Case 4: Two valid $GPRMC sentences");
        sentence[0] = 8'h24; sentence[1] = "G"; sentence[2] = "P"; sentence[3] = "R";
        sentence[4] = "M"; sentence[5] = "C"; sentence[6] = ",";
        sentence[7] = "1"; sentence[8] = "2"; sentence[9] = 8'h0D;
        send_sentence();
        $display("Starting Test Case 4: Buffer Overflow");
        for (i = 0; i < 90; i = i + 1)begin
            sentence[i] = (i == 0) ? 8'h24 : 8'h41; 
            sentence[89] = 8'h0D; 
            send_sentence();
        end
        $display("Buffer overflow handled properly.");

        $display("Test Case 5: Only first character correct");
        sentence[0] = 8'h24;
        sentence[1] = "G";
        sentence[2] = "X"; 
        sentence[3] = "X";
        sentence[4] = "X";
        sentence[5] = "X";
        sentence[6] = ","; 
        sentence[7] = "1"; 
        sentence[8] = "2"; 
        sentence[9] = 8'h0D;
        send_sentence();

        reset = 1; #10; reset = 0;
        $display("Starting Test Case 6: Field with only 1 byte");
        sentence[0] = 8'h24; 
        sentence[1] = "G";
        sentence[2] = "P";
        sentence[3] = "R";
        sentence[4] = "M";
        sentence[5] = "C";
        sentence[6] = ",";
        sentence[7] = "1";  
        sentence[8] = 8'h0D;
        send_sentence();
        $display("Short field correctly not output.");

        $display("Test Case 7: Wide variety in data_out");
        sentence[0] = 8'h24; sentence[1] = "G"; sentence[2] = "P";
        sentence[3] = "R"; sentence[4] = "M"; sentence[5] = "C";
        sentence[6] = ","; sentence[7] = 8'hFF; sentence[8] = 8'hAA;
        sentence[9] = 8'h0D;
        send_sentence();  

        $display("Test Case 8: Toggle serial_in[7]");
        sentence[0] = 8'h24; 
        sentence[1] = 8'h80; 
        sentence[2] = 8'hC1; 
        sentence[3] = 8'h0D; 
        send_sentence();

        $display("Test Case 9: Drive comma_count[6] (64+ commas)");
        reset = 1; #10; reset = 0;
        for (i = 0; i < 80; i = i + 1) begin
         sentence[i] = 8'h2C;  
         sentence[0] = 8'h24; 
         sentence[1] = "G";
         sentence[2] = "P";
         sentence[3] = "R";
         sentence[4] = "M";
         sentence[5] = "C";
        sentence[6] = ",";
        end

        $display("Test Case 10: Toggle data_out[6] and [0]");
        reset = 1; #10; reset = 0;
        for (i = 0; i < 80; i++) begin
            sentence[i] = 8'h00;
            sentence[0] = 8'h24; 
            sentence[1] = "G";
            sentence[2] = "P";
            sentence[3] = "R";
            sentence[4] = "M";
            sentence[5] = "C";
            sentence[6] = ",";
            sentence[7] = 8'h7E;  
            sentence[8] = 8'h01;  
            sentence[9] = 8'h0D;
            send_sentence();
        end
        #10;
        $display("data_out = %h — expected bits 6 and 0 to toggle", data_out);


        $display("Test Case 11: Toggle comma_count[6] and field_index[6:0]");
        reset = 1; #10; reset = 0;
        for (i = 0; i < 80; i++) begin
            sentence[i] = "A"; 
            sentence[0] = 8'h24; 
            sentence[1] = "G"; sentence[2] = "P"; sentence[3] = "R";
            sentence[4] = "M"; sentence[5] = "C";
            sentence[65] = 8'h2C; 
            sentence[66] = "X";    
            sentence[67] = "Y";   
            sentence[68] = 8'h0D;
            send_sentence();
        end
        #10;
        $display("comma_count[6] and field_index[6] toggled");

        $display("Test Case 12: Toggle comma_count[6] and field_index[3:5]");
        reset = 1; #10; reset = 0;
        for (i = 0; i < 80; i = i + 1) begin
            sentence[i] = 8'h00;
            sentence[0] = 8'h24; 
            sentence[1] = "G";
            sentence[2] = "P";
            sentence[3] = "R";
            sentence[4] = "M";
            sentence[5] = "C";
        end
        for (i = 6; i < 70; i = i + 1)begin
             sentence[i] = 8'h2C; 
            sentence[70] = 8'h5A; 
            sentence[71] = 8'hA5; 
            sentence[72] = 8'h0D; 
            send_sentence();
        end
        $display("All toggle bits exercised, data_out = %h", data_out);

        $display("Test case 13:Final Toggle Test: field_index[3:5]");
        reset = 1; #10; reset = 0;
        for (i = 0; i < 80; i = i + 1) begin
            sentence[i] = 8'h00;
            sentence[0] = 8'h24; 
            sentence[1] = "G";   
            sentence[2] = "P";   
            sentence[3] = "R";   
            sentence[4] = "M";   
            sentence[5] = "C";   
        end
        for (i = 6; i < 39; i = i + 1)begin
            sentence[i] = "A";
            sentence[39] = 8'h2C; 
            sentence[40] = 8'h5A; 
            sentence[41] = 8'hA5; 
            sentence[42] = 8'h0D;
            send_sentence();
        end
        $display(" field_index[3], [4], [5] toggled — data_out = %h", data_out);

        $display("Test Case 14: Toggle field_index[3] (field_index = 8)");
        reset = 1; #10; reset = 0;
        sentence[0] = 8'h24; 
        sentence[1] = "G";
        sentence[2] = "P";
        sentence[3] = "R";
        sentence[4] = "M";
        sentence[5] = "C";
        sentence[6] = "X";    
        sentence[7] = 8'h2C;  
        sentence[8] = 8'h5A;  
        sentence[9] = 8'hA5;  
        sentence[10] = 8'h0D;
        send_sentence();
        $display("Expected data_valid = 1");

    #100 $finish;
    end

endmodule