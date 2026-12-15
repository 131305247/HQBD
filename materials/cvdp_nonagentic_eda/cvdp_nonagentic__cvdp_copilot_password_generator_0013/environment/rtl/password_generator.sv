module password_generator #(
    parameter WIDTH = 4  // Length of the password (default is 4 characters)
) (
    input logic clk,
    input logic reset,
    output logic [(WIDTH*8)-1:0] password
);

  logic [7:0] char_array[WIDTH-1:0];
  logic [7:0] counter;
  logic [1:0] char_type;
  int i;

  // Counter Logic
  always @(posedge clk or posedge reset) begin
    if (reset) begin
      counter <= 8'h00;
    end else begin
      counter <= counter + 8'h1;
    end
  end

  // Character Generation Logic
  always @(posedge clk or posedge reset) begin
    if (reset) begin
      for (i = 0; i < WIDTH; i++) begin
        char_array[i] <= 8'h00;
      end
    end else begin
      for (i = 0; i < WIDTH; i++) begin
        char_type = (counter + i) % 4;
        case (char_type)
          0: char_array[i] <= ((counter + char_array[(i+1)%WIDTH]) % 26) + 8'd97;  // Lowercase a-z
          1: char_array[i] <= ((counter + i) % 26) + 8'd65;  // Uppercase A-Z
          2:
          char_array[i] <= ((counter + char_array[(i+WIDTH-1)%WIDTH]) % 14) + 8'd33;  // Special chars
          3: char_array[i] <= ((counter + i) % 10) + 8'd48;  // Numeric 0-9
        endcase
      end
    end
  end

  // Password Packing Logic
  always @* begin
    password = {(WIDTH * 8) {1'b0}};
    for (i = 0; i < WIDTH; i++) begin
      password[i*8+:8] = char_array[i];
    end
  end

endmodule