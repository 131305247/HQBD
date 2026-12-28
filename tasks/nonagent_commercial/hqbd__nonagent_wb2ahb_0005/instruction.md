Create SystemVerilog Assertions (SVA) to verify the correctness of **Wishbone to AHB bridge transactions**. The properties should ensure that Wishbone transactions are correctly translated into AHB transactions and that the interface remains stable and functional under all conditions. Assertions must be created to verify that the bridge operates as expected across different transfer types, alignment scenarios, and handshake signals.

## **Expected Behavior**
Each assertion should validate the correctness of data transfer, handshake signals, and address alignment. In case of failure, the error message must include relevant details such as address, data, control signals, and handshake status for debugging purposes.

## **RTL Specification**
The **Wishbone to AHB Bridge** module converts Wishbone bus transactions into AHB-compliant transactions. It supports single transfers, address alignment, and optional endianness conversion.

### Inputs
- **Wishbone Ports (from WB Master):**
  - `clk_i`: Clock signal for Wishbone operations.
  - `rst_i`: Active-low reset signal to initialize the bridge.
  - `cyc_i`: Indicates a valid Wishbone transaction cycle.
  - `stb_i`: Strobe signal for valid data on the Wishbone interface.
  - `sel_i[3:0]`: Byte enables to select which bytes are active.
  - `we_i`: Write enable signal.
  - `addr_i[31:0]`: Address for the Wishbone transaction.
  - `data_i[31:0]`: Write data from the Wishbone master.
- **AHB Ports (from AHB Slave):**
  - `hclk`: Clock signal for AHB operations.
  - `hreset_n`: Active-low reset signal for the AHB interface.
  - `hrdata[31:0]`: Read data from the AHB slave.
  - `hresp[1:0]`: AHB response signal.
  - `hready`: Indicates when the AHB slave is ready.

### Outputs
- **Wishbone Outputs:**
  - `data_o[31:0]`: Read data back to the Wishbone master.
  - `ack_o`: Acknowledge signal for Wishbone operations.
- **AHB Outputs:**
  - `htrans[1:0]`: AHB transaction type.
  - `hsize[2:0]`: Size of the AHB transfer.
  - `hburst[2:0]`: Burst type (always single in this design).
  - `hwrite`: Write enable signal for AHB transactions.
  - `haddr[31:0]`: Address for the AHB transaction.
  - `hwdata[31:0]`: Write data to the AHB slave.

---

## **Assertions to be Verified**
The following properties should be verified using **SystemVerilog Assertions**:

1. **Write Operation Verification:**  

  - Ensure that when Wishbone requests a write (`cyc_i && stb_i && we_i`), the AHB `hwrite` signal is correctly asserted.

   
2. **Address Alignment Verification:**  

  - Check that the translated Wishbone address (`wb_adr_fixed`) is properly aligned and matches the AHB address (`haddr`).

3. **Read Operation Verification:**  

  - Ensure that a valid Wishbone read (`cyc_i && stb_i && !we_i`) results in `data_o` receiving the correct `hrdata`.

4. **Data Phase Verification:**  

  - Ensure that once the AHB transaction enters the **data phase**, the `hready` signal is asserted.

5. **AHB Transfer Type Validation:**  

  - Ensure that when a Wishbone transaction is active, the corresponding AHB `htrans` signal is **not IDLE (`2'b00`)**.

6. **Acknowledgment Verification:**  

  - Ensure that every Wishbone transaction (`cyc_i && stb_i`) results in an acknowledgment (`ack_o`).

7. **AHB Response Validation:**  

  - Ensure that AHB does not return an **error response (`hresp != 2'b01`)**.

Each assertion should include a **failure message** with key debugging information in case of assertion failure.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
