### Complete the RTL Code for an AXI Stream Multiplexer (`axis_mux`)

Complete the SystemVerilog code of a parameterized AXI Stream Multiplexer (`axis_mux`). The module selects one of the multiple input AXI streams and forwards it to a single output AXI stream based on a selection signal (`sel`). The module should handle the following operations:

- Selects input stream signals (`tvalid`, `tdata`, `tkeep`, `tlast`, `tid`, `tdest`, `tuser`) from `NUM_INPUTS` inputs based on `sel`.
- Generates corresponding output stream signals.
- Ensures valid flow control between master and slave AXI interfaces using `tready`.

---

### **AXI Stream Protocol**

The AXI Stream Protocol (AXIS) is a lightweight and flexible data streaming interface defined as part of the AMBA® 4 specification by ARM. It is used for high-speed data transfer in SoCs, FPGAs, and ASICs. Below are the key features and use cases of AXIS:

#### **Key Features**:
1. **Handshake Mechanism**:
   - Uses `TVALID` and `TREADY` signals for flow control.
   - Data is transferred only when `TVALID` is high, and the receiver asserts `TREADY`.

2. **Data Packaging**:
   - Supports variable packet sizes using `TLAST` to indicate the end of a packet.
   - Byte-wise masking of data is supported via `TKEEP`.

3. **Additional Metadata**:
   - Optional signals like `TID`, `TDEST`, and `TUSER` allow for advanced routing and user-defined auxiliary data.

4. **Decoupled Interfaces**:
   - The AXI Stream protocol allows for independent operation of producer (master) and consumer (slave) using the handshake mechanism.

---

### Design Specification:

The `axis_mux` module has the following features:
1. **Parameterized Inputs**:
   - `C_AXIS_DATA_WIDTH` (Default: 32): Data width for each input/output stream.
   - `C_AXIS_TUSER_WIDTH` (Default: 4): Width of the `TUSER` field.
   - `C_AXIS_TID_WIDTH` (Default: 2): Width of the `TID` field.
   - `C_AXIS_TDEST_WIDTH` (Default: 2): Width of the `TDEST` field.
   - `NUM_INPUTS` (Default: 4): Number of input AXI streams.

2. **Selection Logic**:
   - Uses the `sel` signal to pick the active input stream.
   - Outputs the corresponding `tvalid`, `tdata`, `tkeep`, `tlast`, `tid`, `tdest`, and `tuser` signals.

3. **Flow Control**:
   - Backpressure is supported using `tready`.

---

### Signals

#### **Input Signals**
| **Signal Name**            | **Bit Width**                                                                       | **Description**                                          |
|----------------------------|-------------------------------------------------------------------------------------|----------------------------------------------------------|
| `aclk`                     | 1                                                                                   | Clock signal for the module.                             |
| `aresetn`                  | 1                                                                                   | Active-low reset signal.                                 |
| `sel`                      | `$clog2(NUM_INPUTS)` (2 for `NUM_INPUTS=4`)                                         | Selection signal to choose the active input stream.      | 
| `s_axis_tvalid`            | `NUM_INPUTS` (4 for `NUM_INPUTS=4`)                                                 | Valid signals for each input stream.                     |
| `s_axis_tready`            | `NUM_INPUTS` (4 for `NUM_INPUTS=4`)                                                 | Ready signals from the output interface for each stream. |
| `s_axis_tdata`             | `NUM_INPUTS * C_AXIS_DATA_WIDTH` (128 for `NUM_INPUTS=4`, `C_AXIS_DATA_WIDTH=32`)   | Data signals for each input stream.                      |
| `s_axis_tkeep`             | `NUM_INPUTS * C_AXIS_DATA_WIDTH/8` (16 for `NUM_INPUTS=4`, `C_AXIS_DATA_WIDTH=32`)  | Byte enables for each input stream.                      |
| `s_axis_tlast`             | `NUM_INPUTS` (4 for `NUM_INPUTS=4`)                                                 | End-of-packet indicators for each input stream.          |
| `s_axis_tid`               | `NUM_INPUTS * C_AXIS_TID_WIDTH` (8 for `NUM_INPUTS=4`, `C_AXIS_TID_WIDTH=2`)        | Transaction IDs for each input stream.                   | 
| `s_axis_tdest`             | `NUM_INPUTS * C_AXIS_TDEST_WIDTH` (8 for `NUM_INPUTS=4`, `C_AXIS_TDEST_WIDTH=2`)    | Destination tags for each input stream.                  |
| `s_axis_tuser`             | `NUM_INPUTS * C_AXIS_TUSER_WIDTH` (16 for `NUM_INPUTS=4`, `C_AXIS_TUSER_WIDTH=4`)   | User signals for each input stream.                      |

#### **Output Signals**
| **Signal Name**            | **Bit Width**                            | **Description**                                  |
|----------------------------|------------------------------------------|--------------------------------------------------|
| `m_axis_tvalid`            | 1                                        | Valid signal for the output stream.              |
| `m_axis_tready`            | 1                                        | Ready signal for the output stream.              |
| `m_axis_tdata`             | `C_AXIS_DATA_WIDTH` (32 for default)     | Data signal for the output stream.               |
| `m_axis_tkeep`             | `C_AXIS_DATA_WIDTH/8` (4 for default)    | Byte enables for the output stream.              |
| `m_axis_tlast`             | 1                                        | End-of-packet indicator for the output stream.   |
| `m_axis_tid`               | `C_AXIS_TID_WIDTH` (2 for default)       | Transaction ID for the output stream.            |
| `m_axis_tdest`             | `C_AXIS_TDEST_WIDTH` (2 for default)     | Destination tag for the output stream.           |
| `m_axis_tuser`             | `C_AXIS_TUSER_WIDTH` (4 for default)     | User signal for the output stream.               |

---

### Additional Internal Signals

The `axis_mux` module relies on internal signals to manage selection, flow control, and buffering:

| **Signal Name**      | **Bit Width**                       | **Description**                                    |
|----------------------|-------------------------------------|----------------------------------------------------|
| `sel_reg`            | `$clog2(NUM_INPUTS)`                | Registered version of the `sel` signal.            |
| `frame_reg`          | 1                                   | Indicates ongoing frame transfer.                  |
| `ready_mask_reg`     | `NUM_INPUTS`                        | Tracks which input is ready.                       |
| `in_*`               | Various (`TDATA`, `TKEEP`, etc.)    | Signals from the selected input stream.            |
| `axis_tdata_int`     | `C_AXIS_DATA_WIDTH`                 | Internal data signal for transfer.                 |
| `axis_tkeep_int`     | `C_AXIS_DATA_WIDTH/8`               | Internal byte-enable signal.                       |
| `axis_tlast_int`     | 1                                   | Internal end-of-packet signal.                     |
| `axis_tvalid_int`    | 1                                   | Internal valid signal for transfer.                |
| `temp_*`             | Various (`TDATA`, `TKEEP`, etc.)    | Temporary storage signals for flow control.        |

---

### Edge Cases:
1. **Reset Condition**: On reset (`aresetn = 0`), all outputs should initialize to default values (e.g., `tvalid = 0`, `tdata = 0`, etc.).
2. **Invalid `sel` Value**: If `sel` points to an unconnected input stream, the outputs should remain inactive.
3. **Flow Control**: Properly propagate backpressure between the master and selected slave using `tready`.

---

### Example Operations

#### **Example 1: Single Input Active**
- **Input**:
  - `sel = 2'b01`
  - `s_axis_tvalid[1] = 1`
  - `s_axis_tdata[63:32] = 32'hDEADBEEF`
- **Expected Output**:
  - `m_axis_tvalid = 1`
  - `m_axis_tdata = 32'hDEADBEEF`

#### **Example 2: No Valid Input**
- **Input**:
  - `sel = 2'b10`
  - `s_axis_tvalid[2] = 0`
- **Expected Output**:
  - `m_axis_tvalid = 0`

#### **Example 3: Reset Condition**
- **Input**:
  - `aresetn = 0`
- **Expected Output**:
  - All outputs are set to `0`.

---

### Partial Code:
```systemverilog
`timescale 1ns/1ps

module axis_mux #(
  parameter integer C_AXIS_DATA_WIDTH = 32,
  parameter integer C_AXIS_TUSER_WIDTH = 4,
  parameter integer C_AXIS_TID_WIDTH   = 2,
  parameter integer C_AXIS_TDEST_WIDTH = 2,
  parameter integer NUM_INPUTS         = 4
)(
  input  wire                                   aclk,
  input  wire                                   aresetn,
  input  wire [$clog2(NUM_INPUTS)-1:0]          sel,
  input  wire [NUM_INPUTS-1:0]                  s_axis_tvalid,
  output wire [NUM_INPUTS-1:0]                  s_axis_tready,
  input  wire [NUM_INPUTS*C_AXIS_DATA_WIDTH-1:0]   s_axis_tdata,
  input  wire [NUM_INPUTS*C_AXIS_DATA_WIDTH/8-1:0] s_axis_tkeep,
  input  wire [NUM_INPUTS-1:0]                  s_axis_tlast,
  input  wire [NUM_INPUTS*C_AXIS_TID_WIDTH-1:0] s_axis_tid,
  input  wire [NUM_INPUTS*C_AXIS_TDEST_WIDTH-1:0] s_axis_tdest,
  input  wire [NUM_INPUTS*C_AXIS_TUSER_WIDTH-1:0] s_axis_tuser,
  output wire                                   m_axis_tvalid,
  input  wire                                   m_axis_tready,
  output wire [C_AXIS_DATA_WIDTH-1:0]           m_axis_tdata,
  output wire [C_AXIS_DATA_WIDTH/8-1:0]         m_axis_tkeep,
  output wire                                   m_axis_tlast,
  output wire [C_AXIS_TID_WIDTH-1:0]            m_axis_tid,
  output wire [C_AXIS_TDEST_WIDTH-1:0]          m_axis_tdest,
  output wire [C_AXIS_TUSER_WIDTH-1:0]          m_axis_tuser
);

// Add further implementation for selection and flow control logic here.

endmodule
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
