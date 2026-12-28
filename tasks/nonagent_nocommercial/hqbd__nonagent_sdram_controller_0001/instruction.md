Complete the module named `sdram_controller` in Verilog. The module should meet the specifications below.


---

**Prompt:**

"Write an RTL module in System Verilog for an SDRAM controller :  

## **Module Specification**

Supports the basic SDRAM operations:  
   - **Initialization sequence**: Ensures the SDRAM is properly initialized after reset.  
   - **Read and Write operations**: Handles data transfer based on input control signals.  
   - **Auto-refresh**: Includes a refresh mechanism to maintain SDRAM data integrity, triggered after a specified refresh interval.  

### **Inputs:**  

     - `clk`: System clock.  
     - `reset`: asynchronous active high reset signal. 
     - `addr`: 24-bit address for SDRAM access.  
     - `data_in`: 16-bit input data for write operations.  
     - `read` and `write`: Control signals for read and write operations.  
     - `sdram_dq`: 16-bit output data bus for SDRAM.  
    
### **Outputs:**  

     - `data_out`: 16-bit output data after read operations. 
     - `sdram_clk`: Clock input for SDRAM.
     - `sdram_cke`: In SDRAM, CKE stands for Clock Enable. It is an important control signal used to manage the 
        power state and operational status of the SDRAM device.
     - `sdram_cs`: Chip select for SDRAM.
     - `sdram_ras`: In SDRAM, data is stored in a matrix of rows and columns. To access data, you first need to select 
        the correct row. The RAS signal activates the row in the memory array that corresponds to the                      
        provided row address.
     - `sdram_cas`: After a row is activated using the RAS signal, the CAS signal is used to select a specific column 
        within that row. This combination identifies the exact memory cell being accessed.
     - `sdram_we`: When the WE signal is asserted (high), it indicates that the operation involves writing data to the 
        memory.
     - `sdram_addr`: signal refers to the Address Bus, which is used to specify the memory location being accessed. 
        This address bus works in conjunction with control signals like RAS (Row Address Strobe), CAS (Column 
        Address Strobe), and WE (Write Enable) to identify specific rows,
     - `sdram_ba`: SDRAM_BA signal is used to select one of the banks within the SDRAM during memory 
        operations.
     - `dq_out`: 16-bit Input data bus for SDRAM.

 ## **Implement the Module Logic**

 **Implements an FSM with states for:**  
   - `INIT`: SDRAM initialization.  
   - `IDLE`: Waiting for read, write, or refresh commands.  
   - `ACTIVATE`: Activating the SDRAM row for access.  
   - `READ`: Reading data from SDRAM.  
   - `WRITE`: Writing data to SDRAM.  
   - `REFRESH`: Refreshing the SDRAM rows to maintain data integrity.  



The SDRAM controller includes a simplified initialization sequence that takes 10 clock cycles to complete. After the initialization, the controller transitions to the `IDLE` state, where it waits for read, write, or refresh commands.

While in the `IDLE` state, the controller monitors for read or write requests. If no request is received within 1024 clock cycles, an auto-refresh operation is initiated to maintain SDRAM data integrity.

The Auto Refresh Command is issued by asserting the following control signals:

 - CS (Chip Select): High
 - RAS (Row Address Strobe): High
 - CAS (Column Address Strobe): High
 - WE (Write Enable): Low

While in the `IDLE` state, the controller monitors for read or write requests. If read or write request is received. the controller moves to `ACTIVATE` state. 
The Activate Command is issued by asserting the following control signals:

 - CS (Chip Select): High
 - RAS (Row Address Strobe): High
 - CAS (Column Address Strobe): High


In the next clock cycle the FSM moves to next state which is either `READ` or `WRITE` based on the input signal `read` or `write`. if `read` is signal is high, the FSM moves to `READ` state and if write signal is high the FSM moves to `WRITE` state.

Both read and write operations include an `ACTIVATE` state, which is responsible for activating the SDRAM row for access. After completing each read or write operation, the controller returns to the `IDLE` state, ready to process the next command.
The Read Command is issued by asserting the following control signals:
 - CS (Chip Select): High
 - CKE (Clock Enable) : High
 - RAS (Row Address Strobe): Low
 - CAS (Column Address Strobe): High
 - WE (Write Enable): Low
 
The Write Command is issued by asserting the following control signals:

 - CS (Chip Select): High
 - CKE (Clock Enable) : High
 - RAS (Row Address Strobe): Low
 - CAS (Column Address Strobe): High
 - WE (Write Enable): High


 ## **Task: Complete the Verilog Implementation**

Using the provided specifications, complete the following Verilog template. Ensure correctness and synthesizability.  

```verilog
module sdram_controller (clk,reset,addr,data_in,data_out,read,write,sdram_clk,sdram_cke,sdram_cs,sdram_ras,sdram_cas,sdram_we,sdram_addr,sdram_ba,sdram_dq,dq_out);

// Insert your implementation here

endmodule
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
