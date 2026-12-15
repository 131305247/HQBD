Modify the existing SystemVerilog testbench `tb_VX_skid_buffer.sv` to incorporate checker functionality that validates the behavior of the `VX_skid_buffer` module under randomized input transactions and output backpressure conditions. The testbench already includes mechanisms to generate valid stimuli and simulate output stalls. The objective of this modification is to embed a verification mechanism that confirms correctness of data transfer, ordering, and flow control.

---

### Checker Requirements

#### **Test 1: Data Integrity and Ordering**
- Track all input transactions using a reference **queue** data structure.
- Compare output transactions against the expected values dequeued from this reference model.
- Report mismatches in data content or ordering.

#### **Test 2: Transaction Accounting**
- Maintain counters for input and output events.
- At the end of the test sequence, verify that the number of outputs matches the number of inputs.
- Detect and report any discrepancies in transaction counts.

#### **Test 3: Output Completion Timeout**
- After stimulus generation is complete, allow a defined timeout period for the module to flush all pending outputs.
- If expected outputs are not received within this window, report an incomplete execution.

---

### Implementation Notes
- Use a **SystemVerilog queue** to model expected output behavior in the testbench.
- Insert values into the queue during input transaction events and remove values upon validated output events.
- Integrate the checker flow into the existing test sequence such that the testbench autonomously verifies correctness and reports a summarized result at the end.

---

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
