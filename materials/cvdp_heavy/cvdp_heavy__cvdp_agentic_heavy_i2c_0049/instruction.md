Our verification team has identified that the `router_register` module is completely non-functional.

### Observations from Log Files:

1. **Header Drives Out During `detect_add`**
   - *Symptom observed*: First clock of a new packet shows header byte on `dout` even though FIFO has not been enabled yet.  
   - *Impact*: Down-stream FIFO writes an extra, premature byte, corrupting packet boundaries.

2. **Data Still Sent While `fifo_full` Is High**
   - *Symptom observed*: With `fifo_full = 1`, waveform shows `dout` changing each cycle under `ld_state`.  
   - *Impact*: Back-pressure is ignored, causing FIFO overflow and loss of flow-control credit.

3. **Buffered Byte Never Replayed After a Full Condition**
   - *Symptom observed*: After `fifo_full` de-asserts, the byte that was captured is not re-emitted—stream jumps from N to N + 2.  
   - *Impact*: One payload byte per full event is permanently dropped.

4. **Buffered Byte Overwritten on Consecutive Full Cycles**
   - *Symptom observed*: `full_state_byte` updates on every cycle that `fifo_full` is high, not only the first.  
   - *Impact*: The originally stalled byte is lost if back-pressure lasts longer than one cycle.

5. **Spurious Header Capture When `pkt_valid` = 0**
   - *Symptom observed*: Idle bus noise occasionally appears in the `header` register between packets.  
   - *Impact*: Next packet starts with a wrong address, breaking routing logic.

6. **Header & Buffer Share Same Storage**
   - *Symptom observed*: When FIFO goes full during the header phase, the stored header value is corrupted.  
   - *Impact*: Both the replay buffer and the actual header become invalid, cascading into parity errors.

7. **Parity Calculation Uses Addition & Never Clears**
   - *Symptom observed*: `internal_parity` continues to increment across multiple packets; parity rarely matches.  
   - *Impact*: Every packet (good or bad) is flagged as parity-error downstream.

8. **Parity Byte Not Captured in Normal Flow**
   - *Symptom observed*: `packet_parity` register holds its reset value unless `fifo_full` was asserted on the last data beat.  
   - *Impact*: Parity comparison always mismatches, regardless of real packet integrity.

9. **`low_packet_valid` Stuck High After First Packet**
   - *Symptom observed*: Signal goes high on first packet tail and never returns low.  
   - *Impact*: FSM that relies on this pulse treats every cycle as an end-of-packet, derailing its state sequencing.

10. **`parity_done` Glitches Low on Next `detect_add`**
    - *Symptom observed*: After asserting, `parity_done` is cleared a few cycles later when the next header arrives, creating a double-pulse.  
    - *Impact*: Monitoring logic may miss the short pulse or double-count packets, causing bookkeeping errors.

11. **Error Flag Polarity Inverted**
    - *Symptom observed*: `err` goes high on packets where internal and external parity match, low when they differ.  
    - *Impact*: System reports “error” for good packets and silently passes bad ones.

12. **Blocking Assignments Inside Sequential Block**
    - *Symptom observed*: `dout` shows “X” or race glitches at the clock edge in gate-level simulation.  
    - *Impact*: Potential metastability/timing failures in silicon.

13. **Idle Path Does Not Truly Hold `dout`**
    - *Symptom observed*: With no state strobes active, `dout` occasionally toggles on back-to-back cycles.  
    - *Impact*: Down-stream logic may sample unintended values between packets.

14. **Cumulative Effect: Widespread Data Loss & False Error Alarms**
    - *Symptom observed*: Testbench shows missing bytes, duplicated headers, continuous parity errors, and FIFO overruns.  
    - *Impact*: Packet integrity and flow-control are completely unreliable, rendering the interface unusable.

### Action Required:

Please investigate and resolve the above issues.

You'll find the top module located at `/code/rtl/router/router_register.v`.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
