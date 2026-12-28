`timescale 1ns / 1ps
module sync_serial_communication_tx_rx#(parameter DATA_WIDTH = 16,
                                        parameter CODE_WIDTH = DATA_WIDTH + $clog2(DATA_WIDTH + 1),
                                        parameter CRC_WIDTH = ((DATA_WIDTH)/2),
                                        parameter POLY = 8)(
    input clk,                                      // Clock signal
    input reset_n,                                  // Active low reset signal
    input [2:0] sel,                                // Selection signal for TX block
    input [DATA_WIDTH-1:0] data_in,                 // 64-bit data input for TX block
    output [DATA_WIDTH-1:0] data_out,               // 64-bit data output from RX block
    output done,                                    // Done signal indicating completion
    output parity_error,                            // parity error flag
    input [CODE_WIDTH-1:0] received_1,              // Received encoded data
    input [CODE_WIDTH-1:0] received_2,              // Received encoded data
    input enable_crc_error,                         // enable bit for crc error  generation 
    output [CODE_WIDTH-1:0] encoded_received_TX,    // Encoded output transmitted_ecc
    output [CODE_WIDTH-1:0] encoded_2,              // Encoded output of received_ecc
    output [CRC_WIDTH-1:0] crc_out,                 // crc output
    output error_detected_1,                        // Error detected flag for ECC transmitter
    output error_corrected_1,                       // Error corrected flag for ECC transmitter 
    output error_detected_2,                        // Error detected flag for  ECC receiver
    output error_corrected_2,                        // Error corrected flag for ECC receiver
    output crc_error_detected                       // Error detected flag for CRC
);

// Internal signals
wire tx_out;                       
wire tx_done;                      
wire serial_clk_in;  
wire parity;    
wire [DATA_WIDTH-1:0] data_out_rx;
wire [DATA_WIDTH-1:0] data_out1;
wire [DATA_WIDTH-1:0] data_out2;
wire [CODE_WIDTH-1:0] encoded_received_temp;
wire [CODE_WIDTH-1:0] encoded_received_temp2;
wire [CRC_WIDTH-1:0] crc_out_1;
reg [CRC_WIDTH-1:0] crc_out_temp;
reg [DATA_WIDTH-1:0] data_out_rx_temp;


onebit_ecc#(.DATA_WIDTH(DATA_WIDTH),.CODE_WIDTH(CODE_WIDTH)) uut_onebit_ecc1 (

    .data_in(data_in),
    .encoded(encoded_received_TX),
    .received(encoded_received_temp2),
    .data_out(data_out1),
    .error_detected(error_detected_1),
    .error_corrected(error_corrected_1)
    );

crc_generation# (.DATA_WIDTH(DATA_WIDTH),.CRC_WIDTH(CRC_WIDTH),.POLY(POLY)) uut_crc_1 (

    .clk(clk),
    .rst(!reset_n),
    .data_in(data_in),
    .crc_out(crc_out)

);

assign crc_out_1 = crc_out;

// Instantiate the TX block
tx_block#(.DATA_WIDTH(DATA_WIDTH)) uut_tx_block (
    .clk(clk),                     // Clock input to TX block
    .reset_n(reset_n),             // Reset input to TX block
    .data_in(data_in),             // 64-bit data input to TX block
    .sel(sel),                     // Selection signal to TX block
    .serial_out(tx_out),           // Serial data output from TX block
    .done(tx_done),                // Done signal from TX block
    .serial_clk(serial_clk_in),    // Serial clock output from TX block
    .parity(parity)                // parity bit
);

// Instantiate the RX block
rx_block#(.DATA_WIDTH(DATA_WIDTH)) uut_rx_block (
    .clk(clk),                     // Clock input to RX block
    .serial_clk(serial_clk_in),    // Serial clock input to RX block
    .reset_n(reset_n),             // Reset input to RX block
    .sel(sel),                     // Selection signal to RX block
    .data_in(tx_out),              // Serial data input to RX block
    .parity_in(parity),            // received parity bit
    .data_out(data_out_rx),           // 64-bit data output from RX block
    .done(done),                   // Done signal from RX block
    .parity_error(parity_error)    // parity error flag
    
);

always@(posedge clk or negedge reset_n) begin
    if(!reset_n) begin
        crc_out_temp    <= 0;
        data_out_rx_temp <= 0;
    end
    else begin
    if(done == 1) begin
        if(enable_crc_error == 0) begin
            crc_out_temp <= crc_out_1;
            data_out_rx_temp <= data_out_rx;
        end
        else begin
        crc_out_temp <= crc_out_1;
        data_out_rx_temp <= 1;
        end
    end
    else begin
        crc_out_temp <= 0;
        data_out_rx_temp <= 0;
    end
end
end


onebit_ecc#(.DATA_WIDTH(DATA_WIDTH),.CODE_WIDTH(CODE_WIDTH)) uut_onebit_ecc2 (

    .data_in(data_out_rx),
    .encoded(encoded_2),
    .received(encoded_received_temp),
    .data_out(data_out),
    .error_detected(error_detected_2),
    .error_corrected(error_corrected_2)
    );

crc_detection# (.DATA_WIDTH(DATA_WIDTH),.CRC_WIDTH(CRC_WIDTH),.POLY(POLY)) uut_crc_detection (

    .clk(clk),
    .rst(!reset_n),
    .data_in(data_out_rx_temp),
    .received_crc(crc_out_temp),
    .error_detected(crc_error_detected)

);


assign encoded_received_temp = received_2 | encoded_received_temp2;
assign encoded_received_temp2 = encoded_received_TX;
endmodule

///// tx_block
module tx_block#(parameter DATA_WIDTH = 8)(
    input clk,               // Clock input
    input reset_n,           // Active-low reset input
    input [DATA_WIDTH-1:0] data_in,    // 64-bit parallel data input
    input [2:0] sel,         // Selection input to choose data width
    output reg serial_out,   // Serial data output
    output reg done,         // Done signal indicating completion of transmission
    output serial_clk,       // Clock for serial data transmission
    output reg parity        // parity bit
);

// Internal registers
reg [DATA_WIDTH-1:0] data_reg;       
reg [6:0] bit_count;         
reg [6:0] reg_count;        
reg [6:0] temp_reg_count;    


always @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        // Reset all values on active-low reset
        data_reg     <= {DATA_WIDTH{1'b0}};			     	           
        bit_count    <= 7'h0;			     	           
        reg_count    <= 7'h0;	
        parity       <= 1'b0;	             	       
    end else begin
        if (done == 1'b1) begin
            case (sel)
                3'b000: begin
                    data_reg  <= 64'h0;             	   
                    bit_count <= 7'd0; 
                    parity    <= 1'b0;                    
                end
                3'b001: begin
                    data_reg  <= {56'h0, data_in[7:0] };  
                    bit_count <= 7'd7;
                    parity    <= ^data_in[7:0];              	   
                end
                3'b010: begin
                    if (DATA_WIDTH >= 16) begin
                        data_reg  <= { {(DATA_WIDTH - 16){1'b0}}, data_in[15:0] }; 
                        bit_count <= 7'd15; 
                        parity    <= ^data_in[15:0];
                    end             	   
                end
                3'b011: begin
                    if (DATA_WIDTH >= 32) begin
                        data_reg  <= { {(DATA_WIDTH - 32){1'b0}}, data_in[31:0] };
                        bit_count <= 7'd31;  
                        parity    <= ^data_in[31:0];
                    end            	 
                end
                3'b100: begin
                    if (DATA_WIDTH >= 64) begin
                        data_reg  <={data_in[63:0] };   	   
                        bit_count <= 7'd63; 
                        parity    <= ^data_in[63:0];
                    end             	   
                end
                default: begin
                    data_reg  <= {DATA_WIDTH{1'b0}};             	   
                    bit_count <= 7'h0; 
                    parity    <= 1'b0;              	   
                end
            endcase
           
        end else if (bit_count > 7'h0) begin
            data_reg   <= data_reg >> 1;                   
            bit_count  <= bit_count - 1'b1;                
            
        end
        reg_count <= bit_count;                            
    end
end

// Generate serial clock based on reg_count
//`ifdef SIMULATION
assign  #1 serial_clk = clk && (temp_reg_count !== 7'd0) ; 
//`else
//assign  serial_clk = clk && (temp_reg_count !== 7'd0) ;  
//`endif

always@(posedge clk or negedge reset_n) begin 
    if(!reset_n) begin
        temp_reg_count <= 7'h0;					           
    end
    else begin
        temp_reg_count <= reg_count;			        
    end
end



always@(posedge clk or negedge reset_n) begin 
    if(!reset_n) begin
	   serial_out <= 1'b0;				                
    end
    else if(reg_count > 7'h0 || bit_count > 7'h0) begin
	   serial_out <= data_reg[0];			              
    end
end 

always@(posedge clk or negedge reset_n) begin
    if(!reset_n) begin
        done <= 1'b0;					                  
    end 
    else begin
     if(bit_count == 7'h0) begin
	    done <= 1'b1; 			                          
     end
     else begin 
	    done <= 1'b0;					                  
     end
end
end


endmodule

///// rx_block
module rx_block#(parameter DATA_WIDTH = 8)(
    input wire clk,  			    // clock input
    input wire reset_n,			    // Active-low reset
    input wire data_in,			    // Serial input data	
    input wire serial_clk,		    // Clock signal for serial data
    input wire [2:0] sel,           // Selection output to choose data width
    input wire parity_in,           // received parity
    output reg done,			    // Done signal to indicate data reception complete		
    output reg [DATA_WIDTH-1:0] data_out,  	// Parallel output data after serial operation
    output reg parity_error         // parity_error flag

);

    // Internal registers
    reg [DATA_WIDTH-1:0] data_reg;		    
    reg [7:0] bit_count;		   
    reg [7:0] count;		    

    
    always @(posedge serial_clk or negedge  reset_n) begin
        if (!reset_n) begin		    
            data_reg <= {DATA_WIDTH{1'b0}};		
            bit_count <= 8'd0;		
        end else begin
            if(done == 1'b1) begin                   
                bit_count <= 8'b0;
                data_reg <= {DATA_WIDTH{1'b0}};
            end
            else begin
                 bit_count <= bit_count;			
            end
                bit_count <= bit_count + 1'b1;	     
                data_reg[bit_count]<=data_in; 	     
           end
    end  
    
    
    always@(posedge clk or negedge reset_n) begin
    	if(!reset_n) begin			 	             
    	   count <= 8'd0;					         
           done <= 1'b0;					         
           data_out <= {DATA_WIDTH{1'b0}};					     
           parity_error  <= 1'b0;				 
        end 
        else if(count >= bit_count && count != 8'd0) begin      
           done <= 1'b1;				             
           case(sel)
            3'b000:begin
                data_out <= {DATA_WIDTH{1'b0}};	
                parity_error <= 1'b0;                   
            end
            3'b001:begin
                if(parity_in == (^data_reg[7:0])) begin
                    data_out <= {56'h0, data_reg[7:0]};
                    parity_error <= 1'b0;
                end    
                else begin
                    data_out <= {56'h0, data_reg[7:0]};
                    parity_error <= 1'b1;
                end   
            end
            3'b010:begin
                if (DATA_WIDTH >= 16) begin
                    if(parity_in == (^data_reg[15:0])) begin
                        data_out <= {48'h0, data_reg[15:0]};    
                        parity_error <= 1'b0;
                    end    
                    else begin
                        data_out <= {48'h0, data_reg[15:0]}; 
                        parity_error <= 1'b1;
                    end
                end       
            end
            3'b011:begin
                if (DATA_WIDTH >= 32) begin
                    if(parity_in == (^data_reg[31:0])) begin
                        data_out <= {32'h0, data_reg[31:0]};  
                        parity_error <= 1'b0;
                    end    
                    else begin
                        data_out <= {32'h0, data_reg[31:0]};  
                        parity_error <= 1'b1;
                    end
                end        
            end
            3'b100:begin
                if (DATA_WIDTH >= 64) begin
                    if(parity_in == (^data_reg[63:0])) begin
                        data_out <= {data_reg[63:0]};   
                        parity_error <= 1'b0;
                    end    
                    else begin
                        data_out <= {data_reg[63:0]}; 
                        parity_error <= 1'b1;
                    end 
                end             
            end
            default:begin
                data_out <= {DATA_WIDTH{1'b0}};    
                parity_error <= 1'b0;               
            end
           endcase
        end
        else if(bit_count > 8'd0) begin              
           count <= count+ 1'b1;				     
           done <= 1'b0;					        
        end
        else begin  			                     
           count <= 8'd0;					         
           done <= 1'b0;					           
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
        error_detected = |syndrome; 
    end

    
    always @(*) begin
        corrected_data = received;
        if (error_detected) begin
            corrected_data[syndrome - 1] = ~corrected_data[syndrome - 1]; 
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
        error_corrected = error_detected; 
    end

endmodule

module crc_generation #(
    parameter DATA_WIDTH = 8,       // Width of input data
    parameter CRC_WIDTH = 4,        // Width of CRC output
    parameter POLY = 4'b1101        // Polynomial for CRC
) (
    input [DATA_WIDTH-1:0] data_in, // Input data
    input clk,                      // Clock signal
    input rst,                      // Reset signal
    output reg [CRC_WIDTH-1:0] crc_out // CRC output
);
    integer i;                      // Loop variable
    reg [CRC_WIDTH-1:0] crc_reg;    // Internal CRC register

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

module crc_detection #(
    parameter DATA_WIDTH = 8,           // Width of input data
    parameter CRC_WIDTH = 4,            // Width of CRC
    parameter POLY = 4'b1101            // Polynomial for CRC
) (
    input [DATA_WIDTH-1:0] data_in,     // Input data
    input [CRC_WIDTH-1:0] received_crc, // Received CRC
    input clk,                          // Clock signal
    input rst,                          // Reset signal
    output error_detected           // High if error detected
);

    wire [CRC_WIDTH-1:0] calculated_crc; 

    crc_generation #(
        .DATA_WIDTH(DATA_WIDTH),
        .CRC_WIDTH(CRC_WIDTH),
        .POLY(POLY)
    ) crc_gen (
        .data_in(data_in),
        .clk(clk),
        .rst(rst),
        .crc_out(calculated_crc)
    );

    assign error_detected =  ((calculated_crc != received_crc) && (calculated_crc != 0 && received_crc != 0 ))? 1:0;

endmodule