The verification team has identified **functional inconsistencies** in the `async_fifo` module, which is responsible for providing dual-clock domain FIFO buffering with support for first-word fallthrough, programmable almost full/empty thresholds, and synchronized pointer logic.

While pointer synchronization (`sync_w2r`, `sync_r2w`) and memory access appear structurally intact and the module responds to valid write (`winc`) and read (`rinc`) pulses, the resulting control and data path behavior does not reflect expected FIFO semantics. Specifically:

*   The **`rempty` signal fails to assert** after reset or when the FIFO has been completely read, allowing reads from an empty buffer and violating flow control.
*   The **`awfull` and `arempty` flags do not assert** under correct boundary conditions when only one slot remains or one item is left unread, despite valid configuration values for `AWFULLSIZE` and `AREMPTYSIZE`.
*   The **`rdata` output is corrupted**, returning values that do not match what was written into the FIFO (`0x22` expected, `0xEE` received), even though write and read addressing appears aligned.
*   **Pointer comparison logic fails** near boundary wrap-around conditions, where `wfull` or `rempty` should toggle but remain stuck or flicker incorrectly.
*   Even with `fallthrough` enabled and internal pointers toggling, the **status flags and read output remain unsynchronized**, suggesting either broken Gray code generation or invalid CDC stage updates.

**You'll find**:
The RTL implementation of this block in `/code/rtl/async_fifo.v`.  
The supporting modules are also located in the same directory: `/code/rtl/`

Provide appropriate fix to the required module to ensure proper behavior.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
