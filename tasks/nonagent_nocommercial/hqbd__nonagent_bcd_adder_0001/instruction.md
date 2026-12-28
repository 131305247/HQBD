Complete the given partial SystemVerilog code for a Binary coded decimal (BCD) adder using a hierarchical design structure with full adders as the basic building blocks. BCD is a way of representing decimal digits in binary form. Generally, 4 bits are used to represent values 0 to 9. This BCD adder uses combinational logic to take two 4-bit BCD inputs (a and b) and produce a 4-bit BCD result (sum). The BCD adder must ensure that the result stays within the valid BCD range (0–9) by correcting the result if necessary. 

The design consists of 3 modules:
1. `full_adder` module is used to perform the addition of two single-bit inputs, along with a carry input, producing both a sum output and a carry output. 
2. `four_bit_adder` is used to accept two 4-bit inputs, along with a carry input, to calculate a 4-bit sum and generate a carry output.
3. `bcd_adder` is used to perform addition using the `four_bit_adder` and to apply corrections if required.

### Instructions: 

- **Complete the `four_bit_adder` Module:**
    - Use the fully implemented `full_adder` to complete the 4-bit binary adder using a generate loop to instantiate full_adder modules for bit-wise addition and carry propagation. 

- **Complete the `bcd_adder` Module:**
    - The BCD module consists of three blocks:
        1. **Binary Adder**: The first block is a 4-bit binary adder that calculates the intermediate binary sum.
        2. **Logic Block**: The second block is a logic that detects whether BCD correction is necessary by examining the upper bits of the intermediate binary sum.
        3. **BCD Correction**: The third block uses the output of the binary adder to apply the BCD correction, if required, by adding 6 to the result.

    - The binary addition using the four-bit adder is implemented, while the logic for BCD correction needs to be implemented. The instantiation of the BCD corrector block is in place but not fully operational until the correction logic is added.

### Correction logic of final BCD adder

1. **Case 1: Sum ≤ 9**
   - **Condition:** The sum of the two BCD digits is less than or equal to 9.
   - **Action:** No correction is needed.
   - **Output:** The output of the BCD correction is the same as the output of the binary adder and `cout` will be 0.

4. **Case 2: Sum > 9**
   - **Condition:** The binary sum from the binary adder exceeds 9.
   - **Action:** A correction is required due to both the carry and the sum when the sum exceeds the BCD range. Thus, 6 (0110) is added to the sum.
   - **Output:** The final output from the BCD correction will be the 4-bit truncated output of binary adder + 6, and `cout` will be set to 1.

### Example Cases

| a       | b       | sum      | cout |
|---------|---------|----------|------|
| 4'b0000 | 4'b0000 | 4'b0000  | 1'b0 |
| 4'b0101 | 4'b1000 | 4'b0011  | 1'b1 |
| 4'b1001 | 4'b1001 | 4'b1000  | 1'b1 |
| 4'b0001 | 4'b1001 | 4'b0000  | 1'b1 |

```verilog
module bcd_adder(                
                 input  [3:0] a,             // 4-bit BCD input
                 input  [3:0] b,             // 4-bit BCD input
                 output [3:0] sum,           // The corrected 4-bit BCD result of the addition
                 output       cout           // Carry-out to indicate overflow beyond BCD range (i.e., when the result exceeds 9)
                );
    
wire [3:0] binary_sum;         // Intermediate binary sum
wire binary_cout;              // Intermediate binary carry
wire z1, z2;                   // Intermediate wires for BCD correction
wire carry;                    // Carry for the second adder

    // Instantiate the first four-bit adder for Binary Addition
   four_bit_adder adder1(         
                      .a(a),            
                      .b(b),            
                      .cin(1'b0),       
                      .sum(binary_sum), 
                      .cout(binary_cout) 
                     );
       
    // Insert code to determine BCD correction condition logic
    

    // Instantiate the second four-bit adder for BCD correction
    four_bit_adder adder2(         
                      .a(binary_sum),     
                      .b({1'b0, cout, cout, 1'b0}), 
                      .cin(1'b0),         
                      .sum(sum),          
                      .cout(carry)        
                     );
endmodule     


// Module of four_bit_adder
module four_bit_adder(        
                      input [3:0] a,           // 4-bit input a
                      input [3:0] b,           // 4-bit input b
                      input cin,               // Carry input
                      output [3:0] sum,        // 4-bit sum output
                      output cout              // Carry output
                     );

    wire [2:0] carry;         // Intermediate carry wires

    genvar i;                 // Declare a variable for the generate loop

    generate
        
           // Insert code for four-bit binary adder using full adder 
 
    endgenerate

endmodule     


// Module of full_adder
module full_adder(       
                  input a,     	// First Addend input
                  input b,     	// Second Addend input
                  input cin,   	// Carry input
                  output sum,  	// Sum output
                  output cout  	// Carry output
                );
                  
    assign sum = a ^ b ^ cin;                      // Calculate sum using XOR
    assign cout = (a & b) | (b & cin) | (a & cin); // Calculate carry-out
endmodule

```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
