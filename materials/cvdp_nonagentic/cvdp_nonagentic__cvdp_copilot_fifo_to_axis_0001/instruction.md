Complete the given partial SystemVerilog code for a module `ping_pong_fifo_2_axi_stream` that converts data from a Ping Pong FIFO interface to an AXI Stream protocol format. The module ensures proper synchronization and signaling while handling readiness and transfer controls.

#### Design Specification:
The module fetches data from a Ping Pong FIFO interface and streams it as per the AXI Stream protocol. It handles signals for valid data transfer, readiness, and synchronization. The implementation includes internal buffers for data transfer and should manage cases where data is not ready or the stream interface is not accepting data.

---

### Signals

#### **Ping Pong FIFO Signals**
| **Signal Name**            | **Description**                                        |
|----------------------------|--------------------------------------------------------|
| `i_block_fifo_rdy`         | FIFO ready signal, asserted when data is available.    |
| `o_block_fifo_act`         | FIFO activate signal, indicates a read operation.      |
| `i_block_fifo_data`        | Data output from FIFO, including a `last` signal.      |
| `o_block_fifo_stb`         | FIFO strobe, indicates data has been read.             |
| `i_block_fifo_size`        | Size of the data available in the FIFO.                |

---

#### **AXI Stream Signals**
| **Signal Name**            | **Description**                                        |
|----------------------------|--------------------------------------------------------|
| `o_axi_data`               | Data sent to the AXI Stream interface.                |
| `o_axi_last`               | Indicates the last beat of a packet.                  |
| `o_axi_valid`              | Data valid signal for AXI Stream protocol.            |
| `i_axi_ready`              | Indicates that AXI Stream can accept data.            |
| `o_axi_user`               | User-defined AXI output signal.                       |
| `i_axi_user`               | User-defined AXI input signal.                        |
| `i_axi_clk`                | Clock signal for the AXI Stream interface.            |

---

#### Edge Cases:
- **FIFO Not Ready**: When `i_block_fifo_rdy` is deasserted, no data should be read.
- **AXI Not Ready**: When `i_axi_ready` is deasserted, the data transfer should stall without losing data.

#### Example Operations:

**Example 1: Transfer When Both FIFO and AXI Are Ready**

- **Input**: 
  - `i_block_fifo_rdy = 1'b1`
  - `i_block_fifo_data = {1'b1, 24'hA5A5A5}`
  - `i_axi_ready = 1'b1`
- **Expected Output**: 
  - `o_axi_data = 24'hA5A5A5`
  - `o_axi_last = 1'b1`
  - `o_axi_valid = 1'b1`

**Example 2: FIFO Not Ready**

- **Input**: 
  - `i_block_fifo_rdy = 1'b0`
  - `i_axi_ready = 1'b1`
- **Expected Output**: 
  - `o_axi_valid = 1'b0`
  - `o_block_fifo_act = 1'b0`

#### Partial Code:
```systemverilog
module ping_pong_fifo_2_axi_stream #( 
  parameter logic                              DATA_WIDTH          = 24,
  parameter logic                              STROBE_WIDTH        = DATA_WIDTH / 8,
  parameter logic                              USE_KEEP            = 0,
  parameter logic                              USER_IN_DATA        = 1
)(
  input  logic                                 rst,

  // Ping Pong FIFO Read Interface
  input  logic                                 i_block_fifo_rdy,
  output logic                                 o_block_fifo_act,
  input  logic [23:0]                          i_block_fifo_size,
  input  logic [(DATA_WIDTH + 1) - 1:0]        i_block_fifo_data,
  output logic                                 o_block_fifo_stb,
  input  logic [3:0]                           i_axi_user,

  // AXI Stream Output
  input  logic                                 i_axi_clk,
  output logic [3:0]                           o_axi_user,
  input  logic                                 i_axi_ready,
  output logic [DATA_WIDTH - 1:0]              o_axi_data,
  output logic                                 o_axi_last,
  output logic                                 o_axi_valid
);

// Internal signals
logic [DATA_WIDTH - 1:0] fifo_data_buffer;
logic fifo_valid_buffer;
logic fifo_last_buffer;

// Reset Condition
always_ff @(posedge i_axi_clk or posedge rst) begin
  if (rst) begin
    o_block_fifo_act   <= 1'b0;
    o_axi_valid        <= 1'b0;
    fifo_data_buffer   <= {DATA_WIDTH{1'b0}};
    fifo_valid_buffer  <= 1'b0;
    fifo_last_buffer   <= 1'b0;
  end else begin
    // Complete logic here
  end
end
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
