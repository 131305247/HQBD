Complete the given partial SystemVerilog code for a combinational Data_Reduction module using a hierarchical design structure with Bitwise_Reduction modules as the basic building blocks.

The Data_Reduction module reduces multiple input data elements into a single output data element by applying a specified Boolean operation (AND, OR, XOR, NAND, NOR, XNOR) across corresponding bits from all input elements. The reduction is performed bitwise, meaning each bit of the output data corresponds to the result of reducing the same bit position from all input data elements.


## Interface

### 1. Module Name: `Data_Reduction`

#### Parameters:
- **`REDUCTION_OP`**: 3-bit parameter that defines the Boolean operation applied across input bits at each position. The default is 3'b000, which corresponds to the AND operation. The supported operations are:
  - `AND` = 3'b000;
  - `OR`   = 3'b001;
  - `XOR` = 3'b010;
  - `NAND` = 3'b011;
  - `NOR`   = 3'b100;
  - `XNOR` = 3'b101;
  - Default Operation: When the REDUCTION_OP parameter is not a valid input, the reduction defaults to the AND operation.
 
- **`DATA_WIDTH`**: Specifies the bit width of each input data element, defaulting to 4. It must be a positive integer greater than or equal to 1.
- **`DATA_COUNT`**: Indicates the number of input data elements to be reduced, defaulting to 4. It must be a positive integer greater than or equal to 2
- **`TOTAL_INPUT_WIDTH`**:  Computed as DATA_WIDTH * DATA_COUNT, representing the width of the flattened input array.

#### Inputs:
- **`[TOTAL_INPUT_WIDTH-1:0] data_in`**: A flattened array of multiple input data elements, each of width DATA_WIDTH.

#### Outputs:
- **`[DATA_WIDTH-1:0] reduced_data_out`**: The reduced output data element.

### 2. Module: `Bitwise_Reduction`

#### Parameters:
  - **`REDUCTION_OP`** : 3-bit parameter that defines the Boolean operation and is the same values supported in `Data_Reduction` module. (`AND`, `OR`, `XOR`, `NAND`, `NOR`, `XNOR`).
  - **`BIT_COUNT`** : Number of bits in the input array. Default is 4
#### Inputs:
  - **`[BIT_COUNT-1:0] input_bits`**: Array of bits to reduce.
  
#### Outputs:
  - **`reduced_bit`**: The single bit result of the reduction operation.


## Design Overview

The design consists of two main modules:
1. **Bitwise_Reduction**: The module consolidates several input bits into one output bit by applying a chosen Boolean operation. It receives an array of bits (input_bits) and generates a single-bit output (reduced_bit) based on the specified operation.
   
2. **Data_Reduction**: The module processes multiple input data elements, each DATA_WIDTH bits wide, provided as a flattened array (data_in). It reduces these inputs into a single output data element (reduced_data_out), also DATA_WIDTH bits wide. For each bit position in the output, the module gathers the corresponding bits from all input data elements and uses the Bitwise_Reduction module to compute a single output bit based on the specified Boolean operation.


## Instructions for Implementation

- Complete the  Bitwise_Reduction module for NAND, NOR, or XNOR operations
 
- Complete the  Data_Reduction module 
    - For each bit position in the output, gather the corresponding bits from all input data elements 
    - Use the Bitwise_Reduction module to perform the reduction operation for each bit position.
    - Combine the outputs of all Bitwise_Reduction modules to form the final reduced output data element.

## Assumptions
- Valid Input Data: The data_in input is assumed to always consist of valid binary values (1s and 0s) with a total width equal to TOTAL_INPUT_WIDTH. No handling for invalid input or mismatched width is required.

```
module Data_Reduction
#(
    parameter [2:0] REDUCTION_OP = 3'b000, // Default operation: AND
    parameter DATA_WIDTH         = 4,      // Width of each data element
    parameter DATA_COUNT         = 4,      // Number of data elements
    localparam TOTAL_INPUT_WIDTH = DATA_WIDTH * DATA_COUNT
)
(
    input  wire [TOTAL_INPUT_WIDTH-1:0] data_in,
    output reg  [DATA_WIDTH-1:0]        reduced_data_out
);

    generate
        genvar bit_index;

        // Iterate over each bit position within a single data word
        for (bit_index = 0; bit_index < DATA_WIDTH; bit_index = bit_index + 1) begin : bit_processing
            wire [DATA_COUNT-1:0] extracted_bits;

            //  Insert code to reduce input data elements to a single output

        end
    endgenerate

endmodule


module Bitwise_Reduction
#(
    parameter [2:0] REDUCTION_OP = 3'b000, // Default operation: AND
    parameter BIT_COUNT          = 4       // Number of bits to reduce
)
(
    input  wire [BIT_COUNT-1:0] input_bits,
    output reg                  reduced_bit
);

    // Reduction Operation Codes
    localparam [2:0] AND_OP  = 3'b000;
    localparam [2:0] OR_OP   = 3'b001;
    localparam [2:0] XOR_OP  = 3'b010;
    localparam [2:0] NAND_OP = 3'b011;
    localparam [2:0] NOR_OP  = 3'b100;
    localparam [2:0] XNOR_OP = 3'b101;

    int i;
    reg temp_result; // Intermediate result

    always @(*) begin
        // Initialize result with the first bit
        temp_result = input_bits[0];

        // Reduce bits using the selected operation
        for (i = 1; i < BIT_COUNT; i = i + 1) begin
            case (REDUCTION_OP)
                AND_OP, NAND_OP  : temp_result = temp_result & input_bits[i];
                OR_OP,  NOR_OP   : temp_result = temp_result | input_bits[i];
                XOR_OP, XNOR_OP  : temp_result = temp_result ^ input_bits[i];
                default          : temp_result = temp_result & input_bits[i];
            endcase
        end

        //  Insert code here to perform the remaining operations
       
    end
endmodule
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
