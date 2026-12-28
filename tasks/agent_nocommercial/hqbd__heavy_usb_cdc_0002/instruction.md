I need a top module called `usb_cdc.v` in `/code/usb_cdc/usb_cdc.v`. The module is a USB 2.0 Full Speed Communications Device Class (CDC) implementation with an Abstract Control Model (ACM) subclass, providing a FIFO interface between the USB and external application modules. It should instantiate and connect the following existing submodules as part of its design:

1. **`sie`** (Serial Interface Engine)
   This submodule manages the physical and protocol layers of USB 2.0 Full Speed communication. It handles packet recognition, transaction sequencing, CRC generation and checking, PID generation and checking, and embeds PHY_RX and PHY_TX modules for physical layer operations. It receives USB physical signals, control signals, and endpoint data, and outputs frame information, endpoint addresses, data flow control, and USB physical transmission signals.

2. **`ctrl_endp`** (Control Endpoint)
   This submodule implements IN/OUT Control Endpoint functionality. It manages control transfers by providing device descriptors, maintaining device states (Default, Address, Configured), handling standard device requests (GET_STATUS, SET_ADDRESS, GET_DESCRIPTOR, etc.), and responding to Abstract Control Model (ACM) subclass requests. It interfaces with the SIE module and provides device configuration status and USB enumeration control.

3. **`bulk_endp`** (Bulk Endpoints - Multiple instances via generate)
   This submodule implements IN/OUT Bulk Endpoints with FIFO interfaces for each CDC channel. It handles bulk data transfers between the USB host and application logic through IN/OUT FIFOs. Each instance manages one CDC channel's data flow, providing ready/valid handshaking with the application interface and interfacing with the SIE for USB bulk transactions.

## **USB_CDC Interface Specification**

### **Parameters**
```verilog
parameter VENDORID = 16'h0000,                // USB Vendor ID (16-bit)
parameter PRODUCTID = 16'h0000,               // USB Product ID (16-bit)  
parameter CHANNELS = 'd1,                     // Number of CDC channels (1-7)
parameter IN_BULK_MAXPACKETSIZE = 'd8,        // IN bulk packet size (8,16,32,64 bytes)
parameter OUT_BULK_MAXPACKETSIZE = 'd8,       // OUT bulk packet size (8,16,32,64 bytes)
parameter BIT_SAMPLES = 'd4,                  // USB bit sampling rate (≥4)
parameter USE_APP_CLK = 0,                    // 0=sync, 1=async app clock
parameter APP_CLK_FREQ = 12                   // App clock frequency in MHz
```

### **Clock and Reset Ports**
```verilog
input clk_i,                                  // USB clock (12MHz * BIT_SAMPLES)
input rstn_i,                                 // Active-low async reset
input app_clk_i,                              // Application clock (async mode)
```

### **Application FIFO Interface Ports**
```verilog
// OUT FIFO (USB Host → Application)
output [8*CHANNELS-1:0] out_data_o,           // Output data (8 bits per channel)
output [CHANNELS-1:0] out_valid_o,            // Output valid signals
input [CHANNELS-1:0] out_ready_i,             // Output ready signals

// IN FIFO (Application → USB Host)  
input [8*CHANNELS-1:0] in_data_i,             // Input data (8 bits per channel)
input [CHANNELS-1:0] in_valid_i,              // Input valid signals
output [CHANNELS-1:0] in_ready_o,             // Input ready signals
```

### **USB Status Ports**
```verilog
output [10:0] frame_o,                        // Last USB frame number
output configured_o,                          // Device configured status
```

### **USB Physical Interface Ports**
```verilog
output dp_pu_o,                               // D+ pull-up enable (1.5kΩ)
output tx_en_o,                               // USB transmit enable
output dp_tx_o,                               // D+ transmit data
output dn_tx_o,                               // D- transmit data
input dp_rx_i,                                // D+ receive data
input dn_rx_i                                 // D- receive data
```

## **Key Glue Logic and Functions in USB_CDC**

### **1. Reset Synchronization Logic**
- **Function**: Provides proper reset synchronization for the USB clock domain
- **Implementation**: 2-stage synchronizer (`rstn_sq`) to generate clean internal reset (`rstn`)
- **Details**: Handles asynchronous reset assertion and synchronous deassertion

### **2. Clock Gating Logic** 
- **Function**: Generates clock enable signal for power optimization and timing closure
- **Implementation**: Counter (`clk_cnt_q`) and gate signal (`clk_gate_q`) 
- **Details**: Creates multi-cycle path every BIT_SAMPLES cycles, enabling 12MHz effective operation from higher frequency clock

### **3. Endpoint Multiplexing Logic**
- **Function**: Routes data between SIE and appropriate endpoints based on endpoint address
- **Implementation**: Combinational always block (`u_mux`) with endpoint address decoding
- **Details**: 
  - Control endpoint (endp=0) routes to `ctrl_endp`
  - Bulk endpoints (endp=2*i+1) route to respective `bulk_endp` instances
  - Handles IN data, valid signals, and OUT NAK routing

### **4. Signal Routing and Assignment Logic**
- **Function**: Connects SIE signals to appropriate endpoints with proper addressing
- **Implementation**: Conditional assignments based on endpoint matching
- **Details**:
  - `ctrl2i_*` signals route control endpoint transactions
  - `bulk2i_*` signals route bulk endpoint transactions  
  - ZLP (Zero Length Packet) and STALL signal routing

### **5. Multi-Channel Bulk Endpoint Generation**
- **Function**: Instantiates a configurable number of bulk endpoint pairs
- **Implementation**: Generate block creating CHANNELS instances of `bulk_endp`
- **Details**:
  - Each channel gets dedicated IN/OUT bulk endpoints
  - Endpoint numbering: Channel i uses endpoint 2*i+1
  - Individual FIFO interfaces per channel with proper signal slicing

### **6. Control and Status Signal Management**
- **Function**: Manages USB device control signals and status reporting
- **Implementation**: Direct connections and signal aggregation
- **Details**:
  - Toggle reset signals for endpoint synchronization
  - Bulk/interrupt endpoint enable vectors
  - Device address and configuration management

### **7. Clock Domain Interface**
- **Function**: Supports both synchronous and asynchronous application clock modes
- **Implementation**: Parameter-controlled clock routing to bulk endpoints
- **Details**: 
  - USE_APP_CLK=0: Single clock domain operation
  - USE_APP_CLK=1: Dual clock domain with proper synchronization

---

Ensure that `usb_cdc.v` properly instantiates `sie`, `ctrl_endp`, and the appropriate number of `bulk_endp` instances based on the CHANNELS parameter. The SIE module should handle all internal instantiations of `phy_rx` and `phy_tx`, while each `bulk_endp` should manage its own `in_fifo` and `out_fifo` instances. These submodules are currently present in the `/code/usb_cdc/` directory and implement the complete USB CDC device functionality with proper clock gating, endpoint multiplexing, and multi-channel support.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
