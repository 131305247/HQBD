The verification team has identified functional issues in the `udp_mux` module, which is responsible for forwarding one of several input UDP frames to a shared output interface based on a runtime `select` signal.

While valid UDP frames are received on each input port with correct IP/UDP headers and payload data, the output from the `udp_mux` does not consistently preserve the correctness of selected input frame fields. Despite correct AXI-Stream signaling (`tvalid`, `tready`, `tlast`) and no indication of dropped or stalled frames, multiple data and header integrity issues have been observed. These functional errors manifest consistently across all `select` values and test configurations.

When running testbench against the current buggy RTL implementation, the following incorrect behaviors are observed:

1.  **Unexpected IP Address Directionality Observed**
    
    *   **Expected**: When a valid UDP frame is selected for output, the IP source and destination addresses from the corresponding input header should propagate unchanged to the output. This ensures correct network-layer address semantics and alignment with golden model expectations.
        
    *   **Actual**: The output consistently reflects an inversion of IP addressing roles — the source IP appears where the destination IP is expected, and vice versa. This reversal disrupts downstream matching logic and causes testbench comparisons to fail, particularly in scenarios that validate routing or endpoint address integrity.
        
    
2.  **MAC Address Fields are Misdirected**
    
    *   **Expected**: Output MAC destination/source fields should reflect the selected input frame's values.
        
    *   **Actual**: The `m_eth_dest_mac` is incorrectly set to the source MAC, and vice versa.
        
3.  **UDP Length Field is Incorrectly Modified**
    
    *   **Expected**: The UDP length field (`m_udp_length`) should match the selected input's `s_udp_length`.
        
    *   **Actual**: An offset is erroneously added to this field, which causes misalignment with downstream parsers and the Cocotb testbench expectations.
        
4.  **Payload Content is Corrupted**
    
    *   **Expected**: The output payload (`m_udp_payload_axis_tdata`) must mirror the input byte-for-byte.
        
    *   **Actual**: Every byte appears to have its least significant bit cleared, suggesting a data masking issue in the datapath.
        
5.  **AXI Output Data is Prematurely Asserted**
    
    *   **Expected**: Output `tvalid`, `tdata`, and `tlast` should be driven only during a valid frame transfer.
        
    *   **Actual**: Output signals are asserted unconditionally after reset, even before a valid header is accepted, causing false-positive transactions and testbench assertion failures.
        
6.  **Output Frame Doesn’t Track Input Select Line Properly**
    
    *   **Expected**: Only the stream corresponding to the `select` value should drive output header and payload.
        
    *   **Actual**: Under certain timing conditions, stale values from a previously selected input stream are propagated, breaking input-output port association.
        

Your task:  
Locate the buggy RTL at `/code/rtl/udp_mux.v`.  
Fix the RTL so that all bugs described above are fully resolved. The corrected module must:

*   Forward all header fields (MAC, IP, UDP) unaltered from the selected input stream.
    
*   Maintain AXI stream integrity with correct timing and handshake semantics.
    
*   Preserve payload data without corruption.
    
*   Properly reflect the runtime `select` signal to ensure the correct input stream is chosen.
    

Once updated, place the corrected RTL file in `/code/rtl`, and re-run the existing testbench. All test cases must pass and exhibit the expected bug-free behavior described for each scenario.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
