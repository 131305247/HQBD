Complete the module named `gmii_rx_to_axi_stream` in Verilog. The module should meet the specifications below.

---

Designing a GMII (Gigabit Media Independent Interface) receiver to the AXI-Stream (Advanced eXtensible Interface Stream) module in Verilog requires understanding both protocols and their respective data formats.


## **Module Specification**

GMII: Transmits Ethernet frames using gmii_rx_dv (data valid), gmii_rxd (received data), and gmii_rx_er (error) signals.
AXI-Stream: Streams data using tvalid, tready, tdata, and optionally tlast for end-of-frame signaling.
Define the Interface Signals


### **Inputs:**  

**GMII Input Signals:**
gmii_rx_clk: Clock signal for GMII.
gmii_rxd[7:0]: 8-bit data bus.
gmii_rx_dv: Data valid signal.

### **Outputs:**  
**AXI-Stream Output Signals:**
m_axis_tdata[7:0]: Data bus for AXI-Stream.
m_axis_tvalid: Indicates valid data on the bus.
m_axis_tready: Handshake signal from the downstream AXI-Stream device.
m_axis_tlast: End of frame indicator.
 ## **Implement the Module Logic**

**Frame Detection:**
  - Use `gmii_rx_dv` to detect the start and continuation of a frame. if `gmii_rx_dv` is not one then the incoming data `gmii_rxd` should be ignored.


**AXI-Stream Signaling:**
 - Assert m_axis_tvalid when valid data is available.
 - De-assert m_axis_tvalid if m_axis_tready is low.
 - Generate m_axis_tlast at the end of an Ethernet frame.
 
 ---

## **Task: Complete the Verilog Implementation**

Using the provided specifications, complete the following Verilog template. Ensure correctness and synthesizability.  

```verilog
module gmii_rx_to_axi_stream (
    //GMII Input Signals:
    input wire        gmii_rx_clk,
    input wire [7:0]  gmii_rxd,
    input wire        gmii_rx_dv,

    //AXI-Stream Output Signals:
    output wire [7:0] m_axis_tdata,
    output wire       m_axis_tvalid,
    input wire        m_axis_tready,
    output wire       m_axis_tlast
);

    // State definitions
    localparam IDLE = 2'b00,
               RECEIVING = 2'b01,
               FINISHED = 2'b10;

// Insert your implementation here

endmodule
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
