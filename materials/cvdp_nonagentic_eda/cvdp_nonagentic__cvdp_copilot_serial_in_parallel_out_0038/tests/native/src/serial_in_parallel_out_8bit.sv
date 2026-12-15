`timescale 1ns/1ps
module sipo_top#(parameter DATA_WIDTH = 16,                                   // Width of the shift register
                 parameter SHIFT_DIRECTION = 1,                               // Determines Left or right shift
                 parameter CODE_WIDTH = DATA_WIDTH + $clog2(DATA_WIDTH + 1),  // Encoded width
                 parameter CRC_WIDTH = ((DATA_WIDTH)/2),                      // width of the CRC output
                 parameter POLY = 8'b10101010                                 // Polynomial for CRC
                 ) (
   
   input clk,                                   // Clock input
   input reset_n,                               // Reset input
   input serial_in,                             // Serial input to SIPO
   input shift_en,                              // Shift enable                     
   input [CODE_WIDTH-1:0] received,             // Received encoded data 
   input [CRC_WIDTH-1:0] received_crc,          // Received crc data
   output done,                                 // Done signal indicating completion of shift
   output [DATA_WIDTH-1:0] data_out,            // corrected output of ecc block
   output [CODE_WIDTH-1:0] encoded,             // Encoded output
   output error_detected,                       // Error detected flag
   output error_corrected,                      // Error corrected  flag
   output [CRC_WIDTH-1:0] crc_out,              // CRC output
   output crc_error                             // CRC error detected flag
   
   );

wire [DATA_WIDTH-1:0] parallel_out;
reg [DATA_WIDTH-1:0] crc_in;

serial_in_parallel_out_8bit  #(.WIDTH(DATA_WIDTH),
       .SHIFT_DIRECTION(SHIFT_DIRECTION)
       ) uut_sipo (
        .clk           (clk),               // Clock input
        .reset_n       (reset_n),           // Reset input
        .sin           (serial_in),         // Serial input to SIPO
        .shift_en      (shift_en),          // Shift enable for SIPO
        .done          (done),              // Done signal from SIPO
        .parallel_out  (parallel_out)       // Parallel output from SIPO
    );
 

onebit_ecc#(.DATA_WIDTH(DATA_WIDTH),
            .CODE_WIDTH(CODE_WIDTH)
            ) uut_onebit_ecc1 (
    
    .data_in(parallel_out),
    .encoded(encoded),
    .received(received),
    .data_out(data_out),
    .error_detected(error_detected),
    .error_corrected(error_corrected)
    );

always @(posedge clk or negedge reset_n) begin
    if(!reset_n) begin
    crc_in <= {DATA_WIDTH{1'b0}};
    end
    else begin
        if(done == 1'b1) begin
            crc_in <= parallel_out;
        end
        else begin
            crc_in <= {DATA_WIDTH{1'b0}};
        end
    end
end

crc_generator #(
        .DATA_WIDTH(DATA_WIDTH),
        .CRC_WIDTH(CRC_WIDTH),
        .POLY(POLY)
    ) crc_gen (
    .data_in(crc_in),
    .clk(clk),
    .rst(!reset_n),
    .crc_out(crc_out)
           
);

`ifndef BUG_0
    assign crc_error = (crc_out == received_crc)?1'b0:1'b1;
`else
    assign crc_error = (crc_out == received_crc)?1'b1:1'b0;
`endif

endmodule

module serial_in_parallel_out_8bit  #(
    parameter WIDTH = 64,               // Width of the shift register
    parameter SHIFT_DIRECTION = 1       // Determines if shifting
)(
    input clk,                          // Clock signal
    input reset_n,                      // Active low reset
    input sin,                          // Serial input
    input shift_en,                     // Shift enable signal
    output reg done,                    // Done signal indicating completion of shift
    output reg [WIDTH-1:0] parallel_out // Parallel output
);
    
    localparam COUNT_WIDTH = $clog2(WIDTH); // Calculate width for shift_count
    
    reg [COUNT_WIDTH:0] shift_count;        // Parameterized counter to track number of shifts
    
   
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin                                   
            parallel_out     <= {WIDTH{1'b0}};                
            done             <= 1'b0;                         
            shift_count      <= {COUNT_WIDTH{1'b0}};          
        end else begin
            if (shift_en) begin
                if (SHIFT_DIRECTION) begin
                    parallel_out    <= {parallel_out[WIDTH-2:0], sin}; 
                end else begin
                    parallel_out    <= {sin, parallel_out[WIDTH-1:1]}; 
                end
                shift_count   <= shift_count + 1;                      
            end
            
            if (shift_count == (WIDTH - 1)) begin
                done         <= 1'b1;                                 
                shift_count  <= {COUNT_WIDTH{1'b0}};                  
            end else begin
                done         <= 1'b0;                                  
            end
        end
    end 
endmodule


module onebit_ecc #(
    parameter DATA_WIDTH = 4,                                  // Width of the data input
    parameter CODE_WIDTH = DATA_WIDTH + $clog2(DATA_WIDTH + 1) // Encoded width
)(
    input [DATA_WIDTH-1:0] data_in,                     // Input data
    output reg [CODE_WIDTH-1:0] encoded,                // Encoded output
    input [CODE_WIDTH-1:0] received,                    // Received encoded data
    output reg [DATA_WIDTH-1:0] data_out,               // Corrected output
    output reg error_detected,                          // Error detected flag
    output reg error_corrected                          // Error corrected flag
);

    localparam PARITY_BITS = CODE_WIDTH - DATA_WIDTH;   // Number of parity bits

    reg [PARITY_BITS-1:0] syndrome;                     // Syndrome for error detection
    reg [CODE_WIDTH-1:0] corrected_data;                // Corrected received data


    integer idx_i, idx_j, idx_k;
    integer idx_m, idx_n;
    integer idx_p, idx_q;


    always @(*) begin
        encoded = 0;
        idx_k = 0;


        for (idx_i = 0; idx_i < CODE_WIDTH; idx_i = idx_i + 1) begin
            if ((idx_i + 1) & (idx_i)) begin
                encoded[idx_i] = data_in[idx_k];
                idx_k = idx_k + 1;
            end
        end


        for (idx_i = 0; idx_i < PARITY_BITS; idx_i = idx_i + 1) begin
            encoded[(1 << idx_i) - 1] = 0; 
            for (idx_j = 0; idx_j < CODE_WIDTH; idx_j = idx_j + 1) begin
                if (((idx_j + 1) & (1 << idx_i)) && ((idx_j + 1) != (1 << idx_i))) begin
                    encoded[(1 << idx_i) - 1] = encoded[(1 << idx_i) - 1] ^ encoded[idx_j];
                end
            end
        end
    end


    always @(*) begin
        syndrome = 0; 
        for (idx_m = 0; idx_m < PARITY_BITS; idx_m = idx_m + 1) begin
            for (idx_n = 0; idx_n < CODE_WIDTH; idx_n = idx_n + 1) begin
                if ((idx_n + 1) & (1 << idx_m)) begin
                    syndrome[idx_m] = syndrome[idx_m] ^ received[idx_n];
                end
            end
        end
    end

  
    always @(*) begin
        `ifndef BUG_2
            error_detected = |syndrome; 
        `else
             error_detected = ~|syndrome; 
        `endif
    end

    
    always @(*) begin
        corrected_data = received;
        if (error_detected) begin
            `ifndef BUG_3
                corrected_data[syndrome - 1] = ~corrected_data[syndrome - 1]; 
            `else
                corrected_data[syndrome - 1] = corrected_data[syndrome - 1];
            `endif
        end
    end

 
    always @(*) begin
        idx_q = 0;
        for (idx_p = 0; idx_p < CODE_WIDTH; idx_p = idx_p + 1) begin
            if ((idx_p + 1) & (idx_p)) begin
                data_out[idx_q] = corrected_data[idx_p];
                idx_q = idx_q + 1;
            end
        end
    end


    always @(*) begin
        `ifndef BUG_1
            error_corrected = error_detected; 
        `else
            error_corrected = ~error_detected;
        `endif
    end
endmodule

module crc_generator #(
    parameter DATA_WIDTH = 8,        // Width of input data
    parameter CRC_WIDTH = 4,        // Width of CRC output
    parameter POLY = 4'b1101        // Polynomial for CRC
) (
    input [DATA_WIDTH-1:0] data_in, // Input data
    input clk,                      // Clock signal
    input rst,                      // Reset signal
    output reg [CRC_WIDTH-1:0] crc_out // CRC output
);
    integer i;                     
    reg [CRC_WIDTH-1:0] crc_reg;  

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            crc_out <= 0;           
        end else begin
            crc_reg = 0;           
            for (i = DATA_WIDTH - 1; i >= 0; i = i - 1) begin
                if (crc_reg[CRC_WIDTH-1] ^ data_in[i]) begin
                    crc_reg = (crc_reg << 1) ^ POLY; 
                end else begin
                    crc_reg = crc_reg << 1;
                end
            end
                crc_out <= crc_reg; 
        end
    end

endmodule