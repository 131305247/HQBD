The project is a parameterized SHA-224/SHA-256 engine with an optional Winternitz-OTS (WNTZ) helper mode.
Single- and double-block NIST vectors still pass, but the long 9-block regression and every WNTZ self-test now fail.

---

### RTL directory 

You'll find the top wrapper and WNTZ helper in `/code/src/sha256/rtl/sha256.sv`.

---

### Verification test suite (current status)

* **`sha256_reset_test`** – checks reset/zeroise behaviour → **Pass**
* **`sha256_basic_functionality_test`** – validates SHA-256 single-block vector → **Pass**
* **`sha256_comprehensive_test`** – exercises SHA-224/256 single, double, and 9-block streams → **Fail**
* **Winternitz randomised tests** – functional sweep of WNTZ helper → **Fail**

All tests must report **PASS** after the bug is fixed.

---

### Bug descriptions

**Core**

* Majority-function (`maj`) Boolean expression is incorrect, corrupting state over multi-round sequences.
* Round counter stops after 63 iterations instead of 64, skipping the final compression step.
* Schedule-word request signal `w_next` stays LOW after round 0, so the message schedule never advances beyond **W₀**.
* FSM leaves the *ROUNDS* state using an off-by-one comparison on `t_ctr_reg`, causing digest updates on an incomplete state.
* `digest_valid` flag is not cleared when a new message block starts, leading to stale-flag races.

**SHA256**

* Winternitz FSM reads parameter **J** from message word 5 instead of word 0, producing wrong prefixes.
* FSM can start while the core `ready` flag is still LOW, corrupting the first iteration.
* *OTHERS* state may drop back to IDLE as soon as the core is busy, skipping required hashes.
* Status bit `READY` is asserted one cycle too early, enabling software to overwrite the block before the core is finished.
* Digest-width mask selection is wrong when truncating SHA-256 digests for SHA-224 compatibility inside WNTZ mode.

These faults collectively corrupt digests for any message longer than two blocks and break all Winternitz iterations.

---

Find and resolve the bugs described above.

### Bug Fix requirements

* Restore full SHA-224/256 correctness for **arbitrary-length** messages (including the 9-block regression).
* Ensure Winternitz helper mode completes every scheduled iteration, uses the correct prefix fields, and never overlaps core operations.
* Do **not** change public ports, parameter names, reset semantics, or timing-critical handshakes; synthesis must remain clean.
* Deliver updated, synthesizable versions of the buggy files.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
