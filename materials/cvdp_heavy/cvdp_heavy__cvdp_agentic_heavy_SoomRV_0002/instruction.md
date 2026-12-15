Modify the `PreDecode` module to add an input port `mispred` and an output port `OUT_full`. Usage of these ports can be derived by analyzing their usage in the `Core` module, which has already been modified to take into consideration the new ports of `PreDecode`, and the description given below.

- **mispred (input)**
   - An active-high, synchronous indication that the fetch stage has detected a branch misprediction.
   - If `mispred` is asserted, the module must discard any instructions currently buffered or awaiting output. No decoded instructions may emerge after that cycle until the pipeline is re-initialized and `mispred` is deasserted.
- **OUT_full (output)**
   - An active-high, synchronous backpressure indicator that the module’s internal buffer(s) are completely occupied.
   - Assert OUT_full = 1 if there is no remaining room to accept a new batch of incoming instructions (i.e. 1 clock cycle after buffer count == capacity). In this case also drive the decoded instructions out.
   - De-assert (OUT_full = 0) if at least one slot becomes available again. 
   - Add a counter that tracks the number of unused slots currently available in the instruction buffer. Ranges from 0 (buffer empty) up to BUF_SIZE (buffer completely free).

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
