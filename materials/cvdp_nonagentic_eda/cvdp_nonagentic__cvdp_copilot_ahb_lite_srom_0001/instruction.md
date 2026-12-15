Can you add concurrent assertions in the RTL design of the `ahb_lite_srom` module to enforce correct behavior for both read and write transactions?
**1. Read Transaction-Based Assertion** :
 - For read transactions, the module must immediately produce an OKAY response (i.e. `hresp_o` equals `H_OKAY` and `hreadyout_o` is asserted HIGH ) when a valid transaction is initiated. A valid transaction is signaled by `hsel_i` being high, `htrans_i` being a valid transfer, and `hwrite_i` being de-asserted. 

**2. Write Transaction-Based Assertion** :
 - For write transactions—since the memory is read-only—the module should trigger a two‑cycle error response: one cycle with `hresp_o` set to `H_ERROR` and `hreadyout_o` de-asserted to LOW, followed by a cycle where `hresp_o` remains at `H_ERROR` and `hreadyout_o` is reasserted to HIGH. 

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
