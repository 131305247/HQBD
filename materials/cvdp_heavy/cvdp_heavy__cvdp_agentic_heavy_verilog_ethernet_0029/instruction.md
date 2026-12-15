The verification team has identified critical functional issues in the `udp_demux` module, which is responsible for demultiplexing a single input UDP stream to one of several output interfaces based on a runtime select signal or destination port field.

While valid UDP frames are received on the input interface with correct IP/UDP headers and payload content, the output behavior across all destination ports exhibits persistent integrity violations. Despite the AXI-Stream protocol signals (`tvalid`, `tready`, `tlast`) being properly driven without evidence of dropped transfers or backpressure stalls, the following erroneous behaviors are consistently observed during testbench execution.

### Observed Issues in Buggy RTL Implementation

**1\. Output Stream Misrouting**

*   **Expected:** Each incoming frame should be directed to the correct output port based on the destination port or select signal.
    
*   **Actual:** Frames are often routed to incorrect output ports or duplicated across multiple ports, violating exclusivity and causing mismatches in port-specific validation checks.
    

**2\. Header Field Corruption**

*   **Expected:** The entire IP and UDP header — including MAC addresses, source/destination IPs, ports, and lengths — must be forwarded unmodified to the correct output stream.
    
*   **Actual:** Various fields are observed to be either zeroed, stale (from previous frames), or misaligned (e.g., `m_ip_dest_ip` reflects `m_ip_source_ip` or vice versa).
    

**3\. Payload Data Truncation and Alteration**

*   **Expected:** The payload (`m_udp_payload_axis_tdata`) on the selected output must be byte-for-byte identical to the input.
    
*   **Actual:** The output payload is either truncated before `tlast` is asserted or certain bytes are bit-shifted/masked, resulting in corrupted data.
    

**4\. Premature or Spurious AXI Activity**

*   **Expected:** Each output stream should only assert `tvalid` after a complete and valid frame is received and selected for output.
    
*   **Actual:** One or more `m_udp_payload_axis_tvalid` signals are spuriously asserted right after reset, even without any valid input frame, resulting in testbench assertion failures.
    

**5\. Output Enable Logic Breaks on Backpressure**

*   **Expected:** When an output port is not ready (`tready=0`), the demux should correctly stall and resume the transaction without corrupting or misrouting data.
    
*   **Actual:** The current RTL either drops data or shifts it to another port under backpressure, breaking payload integrity.
    

**6\. Output Frame Stuck or Never Starts**

*   **Expected:** For every valid input frame and active select match, the full frame must be delivered to the corresponding output port in one continuous AXI transfer.
    
*   **Actual:** Frames sometimes never appear at any output or partially appear without `tlast`, causing incomplete or hung transactions.
    

* * *

### Your Task

Locate the buggy RTL at `/code/rtl/udp_demux.v`.  
Fix the RTL so that all bugs listed above are fully resolved. The corrected module must:

*   Accurately decode the demuxing logic to forward each valid UDP frame to exactly one selected output stream.
    
*   Maintain the complete fidelity of all header fields (MAC, IP, UDP) without alteration.
    
*   Transmit the payload content without any corruption, masking, or truncation.
    
*   Ensure that AXI-Stream control signals (`tvalid`, `tready`, `tlast`) are asserted only during valid transfers and only on the selected output.
    
*   Cleanly reset and avoid driving outputs spuriously before valid input frames are available.
    

Once corrected, place the updated RTL file in `/code/rtl`, and re-run the existing testbench. All test cases must pass and must match the expected reference behavior in all valid demux configurations.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
