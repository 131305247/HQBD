You’ll find the `ViterbiDecoder` RTL in `/code/Hardware/Receiver/ViterbiDecoder/ViterbiDecoder.v`

The verification team has identified multiple functional Bugs in the `ViterbiDecoder.v` RTL. Specifically:

* **FSM sequencing errors**

  * In the BPMC state, the counter never advances through all symbol positions before moving on, and on reset, the FSM jumps straight back to BPMC instead of progressing through FIND_MIN → TRCBCK → OUT_STATE.
  * The FIND_MIN state updates `INDEX_MIN` but never resets `min_dist`, leading to stale comparisons.
  * Neither TRCBCK nor OUT_STATE ever advances the FSM out of their loops into the next stage.

* **Branch-metric and path-metric bugs**

  * Only one branch (state 0→0) is handled on the very first symbol; the complementary branch (state 0→32) is not correct.
  * Hamming-distance calculation omits the correct bit positions for the second output bit.

* **Traceback and output errors**

  * During traceback, `output_buffer` is never populated with the recovered bits, so OUT_STATE has nothing valid to shift out.
  * The bit-order indexing in TRCBCK is inverted, so the LSB/MSB ends up in the wrong cycle.

* **Reset and initialization oversights**

  * `Output` comes up as `1'b1` instead of the intended `1'b0`.

**Task:**  
- Analyze the ViterbiDecoder RTL and identify and fix logic bugs in:  
  - State machine transitions  
  - Path metric calculations  
  - Traceback operation  

**Deliverables:**  
Corrected RTL code with all functional fixes

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
