Design an **8-bit barrel shifter** which can shift the bits of an 8-bit input either to the left or to the right based on a control signal. This shift can range from 0 to 7 bits, as specified by another control signal. The operation must complete in **one clock cycle**. The detailed design specification for the **8-bit barrel shifter** is given below :

## Design Specification:

A **barrel shifter** is a digital circuit that shifts a data word by a specified number of bits in one clock cycle. It is commonly used in digital systems like microprocessors to perform rapid shifts of binary numbers, which is useful in operations such as multiplication, division, and data manipulation.

### Module Name:
`barrel_shifter_8bit`

### Key Considerations:
This design should be a **combinational logic**. The output must change immediately based on the input and control signals

### Interface:

#### Inputs:
- **`data_in`** (8-bits, [7:0]): The 8-bit input data. This will be shifted by a number of bits based on the other control signals.
- **`shift_bits`** (3-bits, [2:0]): Determines how many bits to shift the input. This value can range from `3'b000` (no shift) to `3'b111` (7-bit shift).
- **`left_right`** (1-bit): Decides the direction of the shift.
   - `left_right = 1`: Shift left.
   - `left_right = 0`: Shift right.

#### Output:
- **`data_out`** (8-bits, [7:0]): The result after shifting the input. The output can range from 8'b00000000 to 8'b11111111.

### Behavior and Data Flow:
The input data (`data_in`) undergoes a shift operation, either to the left or right, as determined by the `shift_bits` value and the direction indicated by `left_right`. When `data_in` shifts right by the number specified in `shift_bits`, zeros are inserted into the Most Significant Bit (MSB) positions, equal to the value of `shift_bits`. Conversely, when `data_in` shifts left by the `shift_bits` value, zeros are inserted into the Least Significant Bit (LSB) positions, also corresponding in number to `shift_bits`.

### Example Operations:

#### Left Shift Example:
- `data_in` = 8'b11001100, `shift_bits` = 3'b100, `left_right` = 1  
- `data_out` = 8'b11001100 << 4 = 8'b11000000  

#### Right Shift Example:
- `data_in` = 8'b11001100, `shift_bits` = 3'b100, `left_right` = 0  
- `data_out` = 8'b11001100 >> 4 = 8'b00001100  

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
