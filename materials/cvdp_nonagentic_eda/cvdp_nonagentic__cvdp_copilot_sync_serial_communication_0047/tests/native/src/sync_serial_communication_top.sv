`timescale 1ns / 1ps
module sync_serial_communication_tx_rx(
    input clk,                     // Clock signal
    input reset_n,                 // Active low reset signal
    input [2:0] sel,               // Selection signal for TX block
    input [63:0] data_in,          // 64-bit data input for TX block
    output [63:0] data_out,        // 64-bit data output from RX block
    output done,                   // Done signal indicating completion
    output parity_error            // parity error flag
);

// Internal signals
wire tx_out;                       
wire tx_done;                      
wire serial_clk_in;  
wire parity;              

// Instantiate the TX block
tx_block uut_tx_block (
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
rx_block uut_rx_block (
    .clk(clk),                     // Clock input to RX block
    .serial_clk(serial_clk_in),    // Serial clock input to RX block
    .reset_n(reset_n),             // Reset input to RX block
    .sel(sel),                     // Selection signal to RX block
    .data_in(tx_out),              // Serial data input to RX block
    .parity_in(parity),            // received parity bit
    .data_out(data_out),           // 64-bit data output from RX block
    .done(done),                   // Done signal from RX block
    .parity_error(parity_error)    // parity error flag
    
);

endmodule

///// tx_block
module tx_block(
    input clk,               // Clock input
    input reset_n,           // Active-low reset input
    input [63:0] data_in,    // 64-bit parallel data input
    input [2:0] sel,         // Selection input to choose data width
    output reg serial_out,   // Serial data output
    output reg done,         // Done signal indicating completion of transmission
    output serial_clk,       // Clock for serial data transmission
    output reg parity        // parity bit
);

// Internal registers
reg [63:0] data_reg;       
reg [6:0] bit_count;         
reg [6:0] reg_count;        
reg [6:0] temp_reg_count;    


always @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        // Reset all values on active-low reset
        data_reg     <= 64'h0;			     	           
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
                    data_reg  <= {56'h0, data_in[7:0]};  
                    bit_count <= 7'd7;
                    parity    <= ^data_in[7:0];              	   
                end
                3'b010: begin
                    `ifndef BUG_0
                        data_reg  <= {48'h0, data_in[15:0]};   
                        bit_count <= 7'd15; 
                        parity    <= ^data_in[15:0];
                    `else
                        data_reg  <= {61'h0, data_in[2:0]};   
                        bit_count <= 7'd15;
                        parity    <= ~^data_in[15:0];
                    `endif                 	   
                end
                3'b011: begin
                    data_reg  <= {32'h0, data_in[31:0]};   
                    bit_count <= 7'd31; 
                    parity    <= ^data_in[31:0];       	 
                end
                3'b100: begin
                    `ifndef BUG_1
                        data_reg  <= data_in[63:0];  
                        bit_count <= 7'd63; 
                        parity    <= ^data_in[63:0];  
                    `else
                        data_reg  <= {60'h0,data_in[3:0]};   
                        bit_count <= 7'd63;
                        parity    <= ~^data_in[63:0];  
                    `endif          	              	   
                end
                default: begin
                    data_reg  <= 64'h0;             	   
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
module rx_block(
    input wire clk,  			    // clock input
    input wire reset_n,			    // Active-low reset
    input wire data_in,			    // Serial input data	
    input wire serial_clk,		    // Clock signal for serial data
    input wire [2:0] sel,           // Selection output to choose data width
    input wire parity_in,           // received parity
    output reg done,			    // Done signal to indicate data reception complete		
    output reg [63:0] data_out,  	// Parallel output data after serial operation
    output reg parity_error         // parity_error flag

);

    // Internal registers
    reg [63:0] data_reg;		    
    reg [7:0] bit_count;		   
    reg [7:0] count;		    

    
    always @(posedge serial_clk or negedge  reset_n) begin
        if (!reset_n) begin		    
            data_reg <= 64'h0;		
            bit_count <= 8'd0;		
        end else begin
            if(done == 1'b1) begin                   
                bit_count <= 8'b0;
                data_reg <= 64'h0;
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
           data_out <= 64'h0;					     
           parity_error  <= 1'b0;				 
        end 
        else if(count >= bit_count && count != 8'd0) begin      
           done <= 1'b1;				             
           case(sel)
            3'b000:begin
                data_out <= 64'h0;
                parity_error <= 1'b0;                   
            end
            3'b001:begin
                if(parity_in == (^data_reg[7:0])) begin
                    data_out <= {56'h0,data_reg}; 
                    parity_error <= 1'b0;
                end    
                else begin
                    data_out <= {56'h0,data_reg};
                    parity_error <= 1'b1;
                end   
            end
            3'b010:begin
                if(parity_in == (^data_reg[15:0])) begin
                    `ifndef BUG_2
                        data_out <= {48'h0,data_reg};  
                        parity_error <= 1'b0;
                    `else
                        data_out <= {63'h0,data_reg[0]};  
                        parity_error <= 1'b1;
                    `endif
                end    
                else begin
                    data_out <= {48'h0,data_reg};
                    parity_error <= 1'b1;
                end       
            end
            3'b011:begin
                if(parity_in == (^data_reg[31:0])) begin
                    data_out <= {32'h0,data_reg};
                    parity_error <= 1'b0;
                end 
                else begin
                    data_out <= {32'h0,data_reg};
                    parity_error <= 1'b1;
                end        
            end
            3'b100:begin
                if(parity_in == (^data_reg)) begin
                    `ifndef BUG_3
                        data_out <= data_reg; 
                        parity_error <= 1'b0;
                    `else
                        data_out <= {56'h0,data_reg[7:0]}; 
                        parity_error <= 1'b1;
                    `endif
                end    
                else begin
                    data_out <= data_reg;
                    parity_error <= 1'b1;
                end              
            end
            default:begin
                data_out <= 64'h0;    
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