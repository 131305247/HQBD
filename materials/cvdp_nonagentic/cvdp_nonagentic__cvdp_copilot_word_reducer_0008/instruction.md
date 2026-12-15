## Overview of Data_Reduction

The `Data_Reduction` module is a versatile combinational logic component designed to perform bitwise reduction operations across multiple data inputs. It supports a variety of operations, such as AND, OR, and XOR, as well as their complements (NAND, NOR, and XNOR). The module processes multiple input vectors of specified width and combines them into a single reduced output vector of the same width. This is achieved by applying the chosen reduction operation across all corresponding bits from the input vectors.

## Modification Requirements:

Design a parameterized SystemVerilog module named `Bit_Difference_Counter` that computes the Hamming distance between two input vectors of equal width. Hamming distance is a metric used to measure the difference between two binary strings of equal length. It represents the number of positions where the corresponding bits in the two strings differ.

The module should leverage the provided `Data_Reduction` and `Bitwise_Reduction` sub-modules to perform bitwise XOR operations and reductions, ensuring reusability and scalability for different bit widths.

## Interface

### Module Name:
- The module must be named `Bit_Difference_Counter`

### Parameters:
- **BIT_WIDTH**: Defines the width of the input vectors, with a default value of 3. This parameter must be a positive integer greater than or equal to 1.
- **COUNT_WIDTH**: Calculate the width required to represent the maximum possible number of differing bits.

### Inputs:
- **input_A [BIT_WIDTH-1:0]**: The first input vector for bit comparison.
- **input_B [BIT_WIDTH-1:0]**: The second input vector for bit comparison.

### Outputs:
- **bit_difference_count [COUNT_WIDTH-1:0]**: Output representing the number of bits that differ between `input_A` and `input_B`.

## Behavioral Requirements

1. **Bitwise Comparison**:
   - Perform a bitwise XOR operation between input_A and input_B to identify differing bits.
   - Each bit in the result indicates whether the corresponding bits in input_A and input_B are different (1) or the same (0).

2. **Counting Differing Bits**:
   - Count the number of set bits (1s) in the result of the XOR operation.
   - The output bit_difference_count should represent the total number of differing bits.
 
## Constraints and Edge Cases
- **Valid Input Widths**: Inputs `input_A` and `input_B` must be of equal width, defined by `BIT_WIDTH`.
- **Maximum Count**: The maximum possible Hamming distance is `BIT_WIDTH`, `COUNT_WIDTH` should be calculated to accommodate this.

## Example

### Compute the number of differing bits between two 4-bit input vectors.

#### Parameters:
- `BIT_WIDTH = 4`

#### Inputs:
- `input_A = 4'b1011` (binary representation: 1011)
- `input_B = 4'b1101` (binary representation: 1101)

#### Output:
- `bit_difference_count = 3'b010` (binary representation: 010, which equals decimal 2)

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
