The verification team has determined that the current RTL implementation of `udp_ip_rx.v` does not satisfy the functional, protocol, and output signaling requirements as exercised by the provided cocotb testbench (`test_udp_ip_rx.py`). The header extraction logic, payload handoff, AXI signaling, and address/path assignment contain multiple correctness violations, resulting in persistent mismatches between module outputs and the testbench’s golden expectations.

When running `test_udp_ip_rx.py` (located at `/code/harness/35/test_udp_ip_rx.py`) against the current buggy RTL implementation (`/code/rtl/udp_ip_rx.v`), the following incorrect behaviors are observed:

* * *

### 1\. UDP Destination Port is Misreported

  - **Expected:** After parsing the UDP header, `m_udp_dest_port` should be correctly reflected as `0x3C4D`.  
  - **Actual:** The output consistently shows `0x4D3C`, violating the byte order expectation and breaking the test case sequence that depends on matching this destination port value.

* * *

### 2\. MAC and IP Address Directionality is Inverted

  - **Expected:** The received Ethernet destination/source MAC and IP source/destination addresses should propagate correctly through the module and be reflected on their corresponding outputs.  
  - **Actual:** All address directionality is reversed. Specifically, `m_eth_dest_mac` shows the source MAC instead of the destination, and `m_ip_source_ip` reflects the destination IP. This behavior causes golden-model comparisons on the address path to fail.

* * *

### 3\. UDP Payload is Dropped or Never Seen

  - **Expected:** After the UDP header is parsed, the 4-byte payload should propagate through the AXI output interface with proper assertion of `m_udp_payload_axis_tvalid`, `tlast`, and `tdata`.  
  - **Actual:** No payload ever appears on the output AXI interface. The testbench never observes `tvalid` HIGH, and `tlast` is never triggered. The payload handshake logic appears to be completely disabled during functional execution.

* * *

### 4\. AXI Output Fields are Prematurely and Permanently Asserted

  - **Expected:** The AXI stream outputs (`tvalid`, `tuser`, and `tdata`) should only assert in accordance with a valid payload transaction.  
  - **Actual:** These signals are asserted from the first cycle after reset, regardless of data validity. `tvalid` is HIGH, `tuser` is HIGH, and `tdata` defaults to `0xFF`, even when no payload has been received or decoded. This leads to immediate assertion failures when the testbench checks for clean initial state or monitors correct payload start.

* * *

### 5\. Short Payload Transfers Never Complete

  - **Expected:** A packet with a UDP length of 10 (2-byte payload) should cleanly propagate both payload bytes and assert `tlast` after the second byte.  
  - **Actual:** The module either fails to propagate any payload or deadlocks during the short transfer. `tlast` is never asserted, and the testbench times out waiting for output completion, indicating internal state machine stall or handshake breakdown.

* * *

### 6\. Early Termination Conditions Go Undetected

  - **Expected:** If a UDP packet ends early (i.e. fewer bytes arrive than the declared length), the module must flag `error_payload_early_termination` and assert `tuser` on the last output beat.  
  - **Actual:** No error condition is flagged when the payload ends early. `tuser` remains LOW, and the `error_payload_early_termination` signal is never asserted, even in clearly truncated cases, causing the testbench to fail its expected error signaling validation.

* * *

### 7\. Multi-Packet Sequence is Not Handled

  - **Expected:** When two valid UDP packets are delivered back-to-back, the module should process them in order, fully decoding and emitting each packet’s header and payload.  
  - **Actual:** Only the first packet is processed. The second packet is ignored, or the state machine does not re-arm properly. As a result, no output is seen for the second transaction, violating continuity expectations in AXI stream output.

* * *

### Your task:

*   Locate the buggy RTL at `/code/rtl/udp_ip_rx.v`.
*   Fix the RTL so that all the bugs outlined above are resolved.
*   Place the corrected `udp_ip_rx.v` in `/code/rtl`.
*   Run the existing cocotb testbench (`test_udp_ip_rx.py`) and confirm that all tests pass, producing exactly the “Bug-Free RTL behavior” described for each test in the expected results.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
