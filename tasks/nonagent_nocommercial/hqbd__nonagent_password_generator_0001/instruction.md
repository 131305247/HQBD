Complete the given partial SystemVerilog module `password_generator` to implement a Digital Password Generator that generates a random password of configurable `length`. The module should use a counter-based approach to generate pseudo-random characters for the `password`. Below are the requirements:

##
### Functionality

  1. **Parameterization:**
     - `WIDTH`: Specifies the number of characters in the password. Default value: 4.
  2. **Internal Logic:**
     - Use a byte-wide counter (8 bits) to generate pseudo-random numbers.
     - Increment the counter on every clock cycle.
     - Character categories and ranges:
       - Lowercase letters (`a-z`): ASCII 97–122.
       - Uppercase letters (`A-Z`): ASCII 65–90.
       - Special characters (`! to /`): ASCII 33–46.
       - Numeric digits (`0–9`): ASCII 48–57. 
  3. **Character Type Selection:**
     - Use a 2-bit selector (`char_type`) to cycle through the character categories:
       - `00`: Lowercase letters.
       - `01`: Uppercase letters.
       - `10`: Special characters.
       - `11`: Numeric digits.
  4. **Behavior:**
     - The `reset` is asynchronous. On `reset` value HIGH:
       - Set the `counter` to 0.
       - Clear all characters of the `password` output to 0.
     - On each positive edge of `clk`:
       - Increment the `counter`.
       - Use the `counter` value combined with the character index (i) to introduce variability in the password.
       - Assign characters to the `char_array` based on the `char_type` selector:
         - Lowercase: `((counter + char_array[(i+1)%WIDTH]) % 26) + 8'd97`.
         - Uppercase: `((counter + i) % 26) + 8'd65`.
         - Special: `((counter + char_array[(i+WIDTH-1)%WIDTH]) % 14) + 8'd33`.
         - Numeric: `((counter + i) % 10) + 8'd48`. 
  5. **Combine Password:**
     - Use an unpacked array `char_array` internally to store each character temporarily.
     - Pack the `char_array` into the password signal using combinational logic.

##
**Example Usage**
 1. Parameters:
   - `WIDTH` = 4
 2. Inputs:
   - `clk`: Clock signal with 10ns period.
   - `reset`: Asserted LOW to initialize the module.
 3. Outputs:
   - When `reset` is HIGH
     - `password`: Example output `8'h61` _ `8'h4A` _ `8'h23` _ `8'h35` representing the password `aJ#5`.
##

### Partial SystemVerilog Code:

```systemverilog
module password_generator #(
    parameter WIDTH = 4  
) (
    input logic clk,
    input logic reset,
    output logic [(WIDTH*8)-1:0] password 
);

  logic [7:0] char_array[WIDTH-1:0];  
  logic [7:0] counter;  
  logic [1:0] char_type; 

  int i;

  // Insert code here for Counter Logic for pseudo-random generation

  // Insert code here for Generate password characters


endmodule

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
