I have a module `ptp_clock.sv` located in the `/code/rtl` directory. Please modify the module by adding SystemVerilog Assertions (SVA) to verify its timestamp generation logic, drift and offset control, and PPS signal behavior. The assertions should check the following conditions: The assertions should check the following conditions:

* * *

1.  **`ts_96_s_reg_non_negative_assertion`:**  
    Verify that the 96-bit seconds field (`ts_96_s_reg`) is never negative during operation.
    
2.  **`drift_counter_limit_assertion`:**  
    Ensure that the drift counter (`drift_cnt`) always remains less than the programmed drift rate (`drift_rate_reg`).
    
3.  **`seconds_increment_on_ns_overflow_assertion`:**  
    Confirm that the seconds field (`ts_96_s_reg`) increments correctly when the nanoseconds overflow condition (`ts_96_ns_ovf_reg`) is triggered.
    
4.  **`pps_only_on_overflow_internal_assertion`:**  
    Ensure that the internal PPS signal (`pps_reg`) only asserts when a valid overflow condition occurs, i.e., when the nanosecond overflow indicator is low.
    
5.  **`pps_output_only_on_overflow_assertion`:**  
    Ensure that the output PPS signal (`output_pps`) is only asserted in response to a valid overflow transition and not arbitrarily.
    
6.  **`ts_64_fns_reg_width_assertion`:**  
    Verify that the fractional part of the 64-bit timestamp (`ts_64_fns_reg`) remains within its defined width (`FNS_WIDTH`), and does not overflow.
    
7.  **`ts_96_ns_reg_range_assertion`:**  
    Confirm that the nanoseconds field in the 96-bit timestamp (`ts_96_ns_reg`) remains within the valid range of 96'h3FF_FFFFF_FFFFF_FFFFF_FFFFF_FFFFF_FFFFF
    
8.  **`drift_rate_nonzero_assertion`:**  
    Ensure that if drift correction is enabled (`DRIFT_ENABLE`), the `drift_rate_reg` must not be zero, preventing a divide-by-zero or unintended behavior.
    
9.  **`ts_96_fns_reg_width_assertion`:**  
    Verify that the fractional part of the 96-bit timestamp (`ts_96_fns_reg`) does not exceed its bit width (`FNS_WIDTH`) at any point during simulation. 


If any of these conditions are violated during simulation, an appropriate error message should be displayed.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
