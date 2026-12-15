`timescale 1ns / 1ps
module nbit_swizzling_top #(parameter DATA_WIDTH = 16, 
                            parameter CRC_WIDTH = ((DATA_WIDTH)/2), 
                            parameter POLY = 8'b11100110,
                            parameter CODE_WIDTH = DATA_WIDTH + $clog2(DATA_WIDTH + 1)) (
    input [DATA_WIDTH-1:0] data_in,                          // Input data
    input clk,                                               // Clock signal
    input rst,                                               // Reset signal
    input  [CODE_WIDTH-1: 0]  received, 
    output  [CRC_WIDTH-1:0] crc_out,                         // CRC output  
    input   [1:0] sel,                	                     //  2-bit selection signal 
    output  [DATA_WIDTH:0] data_out,                         // Output data of size DATA_WIDTH 
    output  [CODE_WIDTH-1: 0]  encoded,                      //  Output data with hamming code
    output error_detected,
    output error_corrected,
    output [DATA_WIDTH-1:0] ecc_data_out

  
 ); 
  wire [DATA_WIDTH-1:0] swizzled_data;  
    
    nbit_swizzling #(.DATA_WIDTH(DATA_WIDTH)) uut_nbit_swizzling(
    .data_in(data_in),                                        // Input data of size DATA_WIDTH 
    .sel(sel),                	                              //  2-bit selection signal 
    .data_out(data_out)                                       // Output data of size DATA_WIDTH 
    );
    
    assign swizzled_data = data_out[DATA_WIDTH-1:0];

    one_bit_ecc #(.DATA_WIDTH(DATA_WIDTH),
                            .CODE_WIDTH(CODE_WIDTH)
    ) uut_ecc(
    .data_in(data_in),
    .encoded(encoded),
    .received(received),
    .error_detected(error_detected),
    .error_corrected(error_corrected),
    .data_out(ecc_data_out)
    );
    
    crc_generator #(
        .DATA_WIDTH(DATA_WIDTH),
        .CRC_WIDTH(CRC_WIDTH),
        .POLY(POLY)
    ) crc_gen (
    .data_in(swizzled_data),
    .clk(clk),
    .rst(rst),
    .crc_out(crc_out)
    );

       
endmodule


module nbit_swizzling #(parameter DATA_WIDTH = 64)(
    input [DATA_WIDTH-1:0] data_in,                                         // Input data of size DATA_WIDTH 
    input [1:0] sel,                	                                    //  2-bit selection signal 
    output reg [DATA_WIDTH:0] data_out                                      // Output data of size DATA_WIDTH 
);

integer i; 
wire parity_bit;                                                            


assign parity_bit = ^data_in;

always @(*) begin
    case(sel)
        2'b00: begin
            for (i = 0; i < DATA_WIDTH; i = i + 1) begin
                data_out[i] = data_in[DATA_WIDTH-1-i];                      
            end
            data_out[DATA_WIDTH] = parity_bit; 
        end
        
        2'b01: begin
            for (i = 0; i < DATA_WIDTH/2; i = i + 1) begin
                data_out[i]                = data_in[DATA_WIDTH/2-1-i];     
                data_out[DATA_WIDTH/2 + i] = data_in[DATA_WIDTH-1-i];       
            end
            data_out[DATA_WIDTH] = parity_bit; 
        end
        
        2'b10: begin
            for (i = 0; i < DATA_WIDTH/4; i = i + 1) begin
                data_out[i] = data_in[DATA_WIDTH/4-1-i]; 		            
                data_out[DATA_WIDTH/4 + i]   = data_in[DATA_WIDTH/2-1-i];   
                data_out[DATA_WIDTH/2 + i]   = data_in[3*DATA_WIDTH/4-1-i]; 
                data_out[3*DATA_WIDTH/4 + i] = data_in[DATA_WIDTH-1-i];     
            end
            data_out[DATA_WIDTH] = parity_bit; 
        end
        
        2'b11: begin
            for (i = 0; i < DATA_WIDTH/8; i = i + 1) begin
                data_out[i]                  = data_in[DATA_WIDTH/8-1-i];   
                data_out[DATA_WIDTH/8 + i]   = data_in[DATA_WIDTH/4-1-i];   
                data_out[DATA_WIDTH/4 + i]   = data_in[3*DATA_WIDTH/8-1-i]; 
                data_out[3*DATA_WIDTH/8 + i] = data_in[DATA_WIDTH/2-1-i];   
                data_out[DATA_WIDTH/2 + i]   = data_in[5*DATA_WIDTH/8-1-i]; 
                data_out[5*DATA_WIDTH/8 + i] = data_in[3*DATA_WIDTH/4-1-i]; 
                data_out[3*DATA_WIDTH/4 + i] = data_in[7*DATA_WIDTH/8-1-i]; 
                data_out[7*DATA_WIDTH/8 + i] = data_in[DATA_WIDTH-1-i];     
            end
            data_out[DATA_WIDTH] = parity_bit; 
        end
        default: begin
            data_out = data_in;	
            data_out[DATA_WIDTH] = parity_bit; 					                        
        end
    endcase
end


function automatic logic [DATA_WIDTH-1:0] reverse_bits(input logic [DATA_WIDTH-1:0] input_bits, int N);
        logic [DATA_WIDTH-1:0] reversed = '0; // Initialize all bits to 0
        for (int i = 0; i < N; i = i + 1) begin
            reversed[i] = input_bits[N-1-i];
        end
        return reversed;
    endfunction

    logic [DATA_WIDTH/2-1:0] first_half, second_half;
    assign first_half  = data_in[DATA_WIDTH/2-1:0];
    assign second_half = data_in[DATA_WIDTH-1:DATA_WIDTH/2];

    logic [DATA_WIDTH/4-1:0] q1, q2, q3, q4;
    assign q1 = data_in[DATA_WIDTH/4-1:0];
    assign q2 = data_in[DATA_WIDTH/2-1:DATA_WIDTH/4];
    assign q3 = data_in[3*DATA_WIDTH/4-1:DATA_WIDTH/2];
    assign q4 = data_in[DATA_WIDTH-1:3*DATA_WIDTH/4];

    logic [DATA_WIDTH/8-1:0] e1, e2, e3, e4, e5, e6, e7, e8;
    assign e1 = data_in[DATA_WIDTH/8-1:0];
    assign e2 = data_in[DATA_WIDTH/4-1:DATA_WIDTH/8];
    assign e3 = data_in[3*DATA_WIDTH/8-1:DATA_WIDTH/4];
    assign e4 = data_in[DATA_WIDTH/2-1:3*DATA_WIDTH/8];
    assign e5 = data_in[5*DATA_WIDTH/8-1:DATA_WIDTH/2];
    assign e6 = data_in[3*DATA_WIDTH/4-1:5*DATA_WIDTH/8];
    assign e7 = data_in[7*DATA_WIDTH/8-1:3*DATA_WIDTH/4];
    assign e8 = data_in[DATA_WIDTH-1:7*DATA_WIDTH/8];

    always@(*) begin
        if (sel == 2'b00) begin
            logic [DATA_WIDTH-1:0] expected_data; 
            expected_data = reverse_bits(data_in, DATA_WIDTH); 

        end
    end

    always@(*) begin
        if (sel == 2'b01) begin
            logic [DATA_WIDTH-1:0] expected_data;
            expected_data[DATA_WIDTH/2-1:0] = reverse_bits(first_half, DATA_WIDTH/2);
            expected_data[DATA_WIDTH-1:DATA_WIDTH/2] = reverse_bits(second_half, DATA_WIDTH/2);
        end
    end

    always@(*) begin
        if (sel == 2'b10) begin
            logic [DATA_WIDTH-1:0] expected_data;
            expected_data[DATA_WIDTH/4-1:0] = reverse_bits(q1, DATA_WIDTH/4);
            expected_data[DATA_WIDTH/2-1:DATA_WIDTH/4] = reverse_bits(q2, DATA_WIDTH/4);
            expected_data[3*DATA_WIDTH/4-1:DATA_WIDTH/2] = reverse_bits(q3, DATA_WIDTH/4);
            expected_data[DATA_WIDTH-1:3*DATA_WIDTH/4] = reverse_bits(q4, DATA_WIDTH/4);
        end
    end

    always@(*) begin
        if (sel == 2'b11) begin
            logic [DATA_WIDTH-1:0] expected_data;
            expected_data[DATA_WIDTH/8-1:0] = reverse_bits(e1, DATA_WIDTH/8);
            expected_data[DATA_WIDTH/4-1:DATA_WIDTH/8] = reverse_bits(e2, DATA_WIDTH/8);
            expected_data[3*DATA_WIDTH/8-1:DATA_WIDTH/4] = reverse_bits(e3, DATA_WIDTH/8);
            expected_data[DATA_WIDTH/2-1:3*DATA_WIDTH/8] = reverse_bits(e4, DATA_WIDTH/8);
            expected_data[5*DATA_WIDTH/8-1:DATA_WIDTH/2] = reverse_bits(e5, DATA_WIDTH/8);
            expected_data[3*DATA_WIDTH/4-1:5*DATA_WIDTH/8] = reverse_bits(e6, DATA_WIDTH/8);
            expected_data[7*DATA_WIDTH/8-1:3*DATA_WIDTH/4] = reverse_bits(e7, DATA_WIDTH/8);
            expected_data[DATA_WIDTH-1:7*DATA_WIDTH/8] = reverse_bits(e8, DATA_WIDTH/8);
        end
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

module one_bit_ecc #(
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
            if ((idx_i + 1) & idx_i) begin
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
        error_detected = |syndrome;
    end

    always @(*) begin
        corrected_data = received;
        if (error_detected && syndrome <= CODE_WIDTH) begin
            corrected_data[syndrome - 1] = ~corrected_data[syndrome - 1];
        end
    end

    always @(*) begin
        data_out = 0;
        idx_q = 0;
        for (idx_p = 0; idx_p < CODE_WIDTH; idx_p = idx_p + 1) begin
            if ((idx_p + 1) & idx_p) begin
                data_out[idx_q] = corrected_data[idx_p];
                idx_q = idx_q + 1;
            end
        end
    end

    always @(*) begin
        error_corrected = error_detected; 
    end

endmodule