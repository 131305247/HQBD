Complete the module named `dbi_dec` in System Verilog to decode the incoming data to its original form by using `dbi_cntrl` input. while meeting the specifications below.

---


A **Data Bus Inversion (DBI) decoder** is a digital circuit used to reduce power consumption and electromagnetic interference (EMI) in high-speed digital buses. DBI decoder decodes a group of data bits using an additional bit called a control bit, which indicates whether the current data bits received over the bus are in inverted form or not.

For example, in the case of a DBI decoder that processes 40 data bits, the 40-bit input data is divided into two 20-bit groups. Each 20-bit group is associated with a control input signal, and if this control signal is high, the data in the corresponding 20-bit group is inverted; otherwise, no operation is performed on it.

## Design Specification of `dbi_dec` module:

### Interface:

#### Inputs:
- **`data_in`** (40-bits, [39:0]): Data input before DBI logic, that is data input that needed to be decoded.
- **`clk`** (1-bit): Clock signal associated with the input data.
- **`rst_n`**: An active-low asynchronous reset signal. When asserted, this signal resets the internal flip-flops, forcing the output to a known state that is `data_out` to 40'h00_0000_0000.
- **`dbi_cntrl`** (2-bits, [1:0]): The control signal associated with the 20-bit data group.
#### Output:
- **`data_out`** (40-bits, [39:0]): Data output after DBI decoding.

### Description of DBI decoder Functionality:

**Splitting Incoming Data `data_in`:**
The DBI decoder splits the 40-bit `data_in` into two 20-bit groups:
- Group-1: The 20 most significant bits (MSBs).
- Group-0: The 20 least significant bits (LSBs).

**Decoding the Data:**
Each 20-bit group of data is decoded based on the `dbi_cntrl` signal. the LSB of `dbi_cntrl` corresponds to least significant 20 bits of input data `data_in` and similarly for other groups also.
 if this control signal is high, the data in the corresponding 20-bit group is inverted; otherwise, no operation is performed on it, and these groups are combined to generate the final output.


**Reset Behavior (nrst):**
- When the` rst_n` signal is de-asserted (active low):
- All flip-flops in the decoder are reset to a known state (typically logic low).
- The `data_out` signal is held at a known value (e.g., all zeroes) while the reset is active.
### Summary:
The DBI decoder ensures that data is decoded back to its original value without losing any information.


## **Task: Complete the Verilog Implementation**

Using the provided specifications, complete the following System Verilog template. Ensure correctness and synthesizability.  

```verilog
module dbi_dec (
   // Inputs
   input  wire        rst_n,     // Asynchronous reset
   input  wire        clk,       // Clock
   input  wire [39:0] data_in,   // Data input before DBI decoder logic
   input  wire [1:0]  dbi_cntrl, // Indicate data inversion enabled for each group 
   // Outputs
   output wire [39:0] data_out   // Output data after DBI logic
   );


// Insert your implementation here

endmodule


## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
