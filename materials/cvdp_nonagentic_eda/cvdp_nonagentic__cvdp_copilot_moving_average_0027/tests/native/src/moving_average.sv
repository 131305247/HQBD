module moving_average(
    input wire clk,
    input wire reset,
    input wire enable,
    input  wire [11 : 0] data_in,
    output wire [11 : 0] data_out
);

reg [11 : 0] memory [7 : 0];
reg [14 : 0] sum;
reg [2  : 0] write_address;
wire [2 : 0] next_address;
reg [11 : 0] read_data;

assign next_address=write_address + 1'b1;
assign data_out=sum[14 : 3];

    // write current input to memory
    integer i;
    always @(posedge clk ) begin
    `ifndef BUG_0
        if (reset == 1'b1) begin
    `else
        if (reset == 1'b0) begin
    `endif
            for (i = 0 ;i < 8 ; i = i + 1 ) begin
                memory[i]<='h0;
            end
        end else begin
            if(enable==1'b1)begin
            `ifndef BUG_1
                memory[write_address]<=data_in;
            `else
                memory[next_address]<=data_in;
            `endif
            end
        end
    end

    // read the oldest element written to memory
    always @(posedge clk ) begin
    `ifndef BUG_0
        if (reset == 1'b1) begin
    `else
        if (reset == 1'b0) begin
    `endif
            read_data<='h0;
        end else begin
            if(enable==1'b1)begin
                read_data<=memory[next_address];
            end
        end
    end

    // increase the write address to move onto the next data
    always @(posedge clk ) begin
    `ifndef BUG_0
        if (reset == 1'b1) begin
    `else
        if (reset == 1'b0) begin
    `endif
            write_address<='h0;
        end else begin
            if(enable==1'b1)begin
            `ifndef BUG_2
                write_address<=write_address + 'd1;
            `else    
                write_address<=write_address + 'd3;
            `endif
            end
        end
    end

    // calculate sum by adding the latest data to the sum and substracting the oldest data
    always @(posedge clk ) begin
    `ifndef BUG_0
        if (reset == 1'b1) begin
    `else
        if (reset == 1'b0) begin
    `endif
            sum<='h0;
        end else begin
            if(enable==1'b1)begin
                sum<=sum+data_in-read_data;
            end
        end
    end

endmodule
