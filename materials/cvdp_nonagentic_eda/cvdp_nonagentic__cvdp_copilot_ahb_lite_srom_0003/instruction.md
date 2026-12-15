Can you add concurrent assertions in the RTL design of the `ahb_lite_srom` module to ensure that the module correctly implements its control and data path functions? Specifically:

**1. Chip Select Generation Assertion**:
When a valid AHB transaction is initiated—i.e., when `hsel_i` is high, `htrans_i` indicates a valid transfer when it holds 2'b10 or 2'b11, and `hready_i` is asserted HIGH —the chip select output (cs) should be asserted HIGH.

**2. Address Calculation Assertion**:
When the chip select (`cs`) is LOGIC HIGH, the address output (`addr`) must equal the AHB address input (`haddr_i`) shifted right by the number of byte-selection bits (`64 bits`).

**3. Data Pass-Through Assertion**:
The read data output (`hrdata_o`) should always follow the SROM data input (`rdata`).

Provide the appropriate SystemVerilog property‑based concurrent assertions to be inserted into the RTL code.

## Interface:
### **Inputs:**
- `hclk (1-bit)`: The positive edge clock signal that drives the module.
- `hreset_n (1-bit)`: Active-low asynchronous reset signal which initializes the module.
- `haddr_i (32-bit,[31:0])`: The address bus input from the AHB bus used to select the memory location.
- `hwdata_i (64-bit,[63:0])`: Data input for write transactions coming from the AHB bus.
- `hsel_i (1-bit)`: AHB slave select signal indicating that the device is being addressed.
- `hwrite_i (1-bit)`: Write enable signal; when high, it indicates a write transaction, and when low, a read transaction.
- `hready_i (1-bit)`: Indicates that the AHB bus is ready for a new transaction.
- `htrans_i (2-bit,[1:0])`: Transfer type signal that specifies the nature of the transaction (idle, sequential, or non-sequential).
- `hsize_i (3-bit,[2:0])`: Specifies the size (in bytes) of the current transfer.
- `rdata (64-bit,[63:0])`: Data input coming from the SROM, which is passed to the AHB bus during read transactions.

### **Outputs**:
- `hresp_o (1-bit)`: AHB response signal that indicates the status of the transaction—H_OKAY (0) for successful operations or H_ERROR (1) for errors.
- `hreadyout_o (1-bit)`: Indicates whether the SROM is ready to complete the current transaction.
- `hrdata_o (64-bit,[63:0])`: Data output to the AHB bus, directly passed from the SROM.
- `cs (1-bit)`: Chip select signal for the SROM, activated when a valid transaction is initiated.
- `addr (32-bit,[31:0])`: Address output to the SROM, derived from the AHB address input by shifting right by the number of byte-select bits.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
