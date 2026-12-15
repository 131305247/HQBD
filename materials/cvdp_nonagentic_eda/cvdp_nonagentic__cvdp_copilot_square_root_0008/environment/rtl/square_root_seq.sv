module square_root_seq #(parameter WIDTH = 16) (
    input clk, rst, start,
    input wire [WIDTH-1:0] num,
    output reg done,
    output reg [WIDTH/2-1:0] final_root
);
   localparam IDLE = 1'b0;
   localparam COMPUTE = 1'b1;
   
    reg [WIDTH-1:0] remainder;
    reg [WIDTH-1:0] odd;
    reg [WIDTH/2-1:0] root;
    reg  state;
    
    always @(posedge clk or posedge rst) 
    begin
        if (rst) 
        begin
          state <= IDLE;
          remainder <= {WIDTH{1'b0}};
          odd <= 1; 
          root <= 0;
          done <= 0;
          final_root <= 0;
        end 
        else 
        begin
            case (state)
                IDLE: 
                begin
                    done <= 0;
                    if (start) 
                    begin
                        remainder <= num; 
                        odd <= 1; 
                        root <= 0;
                        state <= COMPUTE; 
                    end
                end
                COMPUTE: 
                begin
                    if (remainder >= odd) 
                    begin
                        remainder <= remainder - odd; 
                        odd <= odd + 2; 
                        root <= root + 1; 
                    end 
                    else 
                    begin
                        final_root <= root; 
                        done <= 1; 
                        state <= IDLE; 
                    end
                end
                default: 
                begin
                  state <= IDLE;
                  remainder <= {WIDTH{1'b0}};
                  odd <= 1; 
                  root <= 0;
                  done <= 0;
                  final_root <= 0; 
                end
            endcase 
        end
    end
endmodule