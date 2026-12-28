
module binary_to_one_hot_decoder #(
    parameter       BINARY_WIDTH        = 5,   
    parameter       OUTPUT_WIDTH        = 32   
) (
    input   wire    [BINARY_WIDTH-1:0]  binary_in,   
    output  reg    [OUTPUT_WIDTH-1:0]  one_hot_out  
);
    genvar i;
    generate
        `ifdef BUG_0
            for (i = 0; i < OUTPUT_WIDTH; i = i + 2) begin : per_output
                
                always @(*) begin
                    
                    one_hot_out[i] = (binary_in == i);
                end
            end
        `elsif BUG_1
            for (i = 0; i < OUTPUT_WIDTH; i = i + 1) begin : per_output
                
                always @(*) begin
                    
                    one_hot_out[OUTPUT_WIDTH-i-1] = (binary_in == i);
                end
            end
        `elsif BUG_2
            for (i = 0; i < OUTPUT_WIDTH; i = i + 1) begin : per_output
                
                always @(*) begin
                    
                    one_hot_out[i] = (binary_in == OUTPUT_WIDTH-i );
                end
            end
        `else
            for (i = 0; i < OUTPUT_WIDTH; i = i + 1) begin : per_output
                
                always @(*) begin
                    
                    one_hot_out[i] = (binary_in == i);
                end
            end
        `endif
    endgenerate

endmodule

