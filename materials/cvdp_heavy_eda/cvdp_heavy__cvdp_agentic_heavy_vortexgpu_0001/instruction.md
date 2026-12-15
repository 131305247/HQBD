Please modify the module `VX_fifo_queue` by adding **SystemVerilog Assertions (SVA)** to verify correct FIFO behavior, including pointer movement, occupancy count, and flow control flags. The assertions should cover the following conditions:

The assertions should be written assuming the following parameter values:

- `DATAW     = 1`  
- `DEPTH     = 2`  
- `ALM_FULL  = 1`  
- `ALM_EMPTY = 1`  
- `OUT_REG   = 0`  
- `LUTRAM    = 1`  
- `SIZEW     = 2`

**1. fifo_ptrs_reset_assertion:**  
Verifies that both write and read pointers are initialized to zero after reset.

**2. wr_ptr_incr_on_push_assertion:**  
Ensures the write pointer increments correctly by 1 on every valid `push`.

**3. rd_ptr_incr_on_pop_assertion:**  
Ensures the read pointer increments correctly by 1 on every valid `pop`.

**4. alm_full_threshold_assertion:**  
Checks that if  `alm_full` does not assert, the FIFO size is less than `ALM_FULL`.

**5. alm_empty_threshold_assertion:**  
Checks that if `alm_empty` remains deasserted, the FIFO size exceeds `ALM_EMPTY`.

**6. wr_ptr_stable_no_push_assertion:**  
Checks that the write pointer remains unchanged when `push` is not asserted.

**7. rd_ptr_stable_no_pop_assertion:**  
Checks that the read pointer remains unchanged when `pop` is not asserted.

**8. size_increase_on_push_assertion:**  
Confirms that the FIFO size increases by 1 on a valid push without pop, and no full condition.

**9. size_decrease_on_pop_assertion:**  
Confirms that the FIFO size decreases by 1 on a valid pop without push, and no empty condition.

**10. size_stable_on_push_pop_assertion:**  
Verifies that the size remains the same when both `push` and `pop` are asserted simultaneously.

If any of these conditions are violated during simulation, an appropriate error message should be displayed.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
