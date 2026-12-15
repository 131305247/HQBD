Add **SystemVerilog Assertions (SVA)** to validate the behavior of the `write_buffer_merge` module. The assertions should ensure that the module correctly handles write operations, maintains address stability, and asserts output signals appropriately.  

## **RTL Design Overview**  
The `write_buffer_merge` module is responsible for **buffering and merging write operations** before sending them to memory. It collects multiple small write transactions and outputs a larger, merged write. 

### **Key Components of the Module**  
- **`write_count`**: Tracks the number of write operations stored in the buffer.  
- **`base_addr`**: Stores the starting address for the merged transaction.  
- **`merged_data`**: Holds the accumulated write data before output.  
- **`write_complete`**: Signals when the buffer is full and ready to send data.  
- **`wr_en_out`**: Indicates that a merged write is available.  
- **`wr_en_in`**: Indicates that valid input data is available.  
- **`wr_addr_in` & `wr_data_in`**: Input address and data for the merged write.  
- **`wr_addr_out` & `wr_data_out`**: Output address and data for the merged write.  

## **Assertion Details**  
The assertions should verify the following conditions:  
- **Write Counter Bounds:** `write_count` should **never exceed** `BUFFER_DEPTH - 1`.  
- **Base Address Stability:** `base_addr` should **only update** when `write_count == 0` and `wr_en_in == 1`.  
- **Write Completion Signal:** `write_complete` should **assert correctly** when `write_count == BUFFER_DEPTH - 1` and `wr_en_in` is active.  
- **Write Enable Output Behavior:** `wr_en_out` should **assert only when** `write_complete` is asserted.  

## **Expected Behavior**  
If any of the assertions fail, they should generate an **error message** indicating the incorrect behavior.


## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
