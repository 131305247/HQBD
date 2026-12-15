The `ldpcenc_cu` module is the controller unit for a Wi-Fi LDPC encoder. You need to check the bug and fix it in the controller unit of a Wi-Fi LDPC encoder. This module implements a four‐phase FSM (IDLE → MESSAGE → WAIT → PARITY → IDLE) that:

1. Initializes symbol‐length counters based on the chosen code rate and word length at packet start.
2. Streams message symbols, gating on a sub‐symbol validity counter.
3. Waits briefly.
4. Emits parity symbols.
   A three-stage input pipeline captures and forwards data samples, and handshake signals manage ready/valid flow to the rest of the encoder.

`ldpcenc_cu` module is present in the path '/code/rtl/ldpcenc/ldpcenc_cu.v'

---

**In-Depth Test Description**
A specialized verification harness exercises the controller through four targeted scenarios. Any deviation from the expected behavior flags an error, causing the suite to fail on the original RTL and pass only on a correct implementation.

1. **Message-Phase Counter Validation**

   * **Goal:** Ensure the main symbol counter advances only when genuine, valid data cycles occur.
   * **Procedure:** After reset and a packet start, drive a repeating pattern where the sub‐symbol counter wraps but the valid‐data indicator is deasserted on certain cycles. Watch for any unintended counter increments during those invalid cycles.

2. **Parity-Phase Counter Validation**

   * **Goal:** Confirm the symbol counter reliably advances on each wrap of the sub-symbol counter during parity emission, regardless of new inputs.
   * **Procedure:** Push through the message phase with continuous valid inputs, then in parity alternate valid/invalid signals so the sub-symbol counter still wraps. After each wrap, could you verify the symbol counter has stepped exactly once?

3. **Data-Pipeline Integrity Check**

   * **Goal:** Verify that the three-stage data registers only capture new samples during message streaming and remain frozen during parity emission.
   * **Procedure:** Feed a distinctive sequence to populate the pipeline, latch the register values at the end of message streaming, then continue cycling through parity with arbitrary inputs. Any change in the latched values indicates a failure.

4. **End-to-End Sequence Verification**

   * **Goal:** Exercise the full FSM path (IDLE → MESSAGE → WAIT → PARITY → IDLE) under nominal conditions.
   * **Procedure:** Trigger a packet, drive valid data only in the message phase, record each observed state on every clock, and confirm the recorded sequence matches the expected progression. It returns to idle within a bounded cycle count.

---

**Bug Description**

1. **Message-Phase Counter Misbehavior:** The symbol counter sometimes advances even when no valid data is present, dropping or duplicating symbols.
2. **Parity-Phase Counter Misbehavior:** The symbol counter can fail to advance when the sub-symbol counter wraps, skipping parity symbols.
3. **Pipeline Misbehavior:** The input pipeline registers update during the parity phase when they should remain constant, corrupting output alignment.

---

**Fix Requirements**

* Restrict the message-phase symbol counter so that it only increments on fully valid data cycles.
* Ensure the parity-phase symbol counter steps on every sub-symbol wrap, independent of new data arrival.
* Gate the three-stage pipeline so it captures during message streaming and remains static throughout the parity phase.

Produce a corrected controller implementation that satisfies all four verification scenarios without errors.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
