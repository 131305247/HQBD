# Enhanced RTL Module: `barrel_shifter`

Modify the RTL code `barrel_shifter` to enhance its functionality by introducing **mode-based operations** and **customizable masking** to support a wider range of applications. The enhanced RTL module `barrel_shifter` will include the following specifications:

## New Features:

### 1. Mode-Based Operations:
Introduce a **3-bit mode signal** (`mode [2:0]`) to define the type of operation:
  
- *`000`*: Perform a logical shift operation.
- *`001`*: Perform an arithmetic shift operation, with sign extension during right shifts.
- *`010`*: Perform a rotate operation, circularly shifting the input data.
- *`011`*: Perform a custom mask-based shift using an additional mask input.
- *`100`*: XOR the shifted data with the input mask, providing advanced data manipulation capabilities.
- *Other Values*: Invalid Mode  

### 2. Custom Mask-Based Shift:
Support a custom operation for **`mode [2:0] = 011`**, allowing the use of an additional input signal, `mask` (`data_width` bits, `[data_width-1:0]`). The mask will be applied to the shifted data, enabling masked left or right shifts:
  
- **Masked Left Shift**: `(data_in << shift_bits) & mask`  
- **Masked Right Shift**: `(data_in >> shift_bits) & mask`  

### 3. XOR with Shifted Data and Mask:
Enable XOR functionality for **`mode [2:0] = 100`**:
  
- **XOR after Left Shift**: `(data_in << shift_bits) ^ mask`  
- **XOR after Right Shift**: `(data_in >> shift_bits) ^ mask`

### 4. Error Handling:
Incorporate a 1-bit `error` output signal to flag invalid modes:
  
- When the `mode` input is invalid (i.e., not one of the defined modes), the output `data_out` will default to zero.
- The `error` signal will be set to `1` to indicate an invalid mode condition.

## Summary of Enhancements:

| Mode (`mode [2:0]`) | Operation                       | Description                                                                 |
|----------------------|---------------------------------|-----------------------------------------------------------------------------|
| `000`                | Logical Shift                  | Standard logical left or right shift.                                      |
| `001`                | Arithmetic Shift               | Includes sign extension for right shifts.                                  |
| `010`                | Rotate                         | Circular shift, wrapping shifted bits.                                     |
| `011`                | Custom Mask-Based Shift        | Applies a mask to shifted data for enhanced control.                       |
| `100`                | XOR with Shifted Data and Mask | XOR operation between the shifted data and the mask.                       |
| Invalid              | Error                          | `data_out = 0` and `error = 1`.                                            |


## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
