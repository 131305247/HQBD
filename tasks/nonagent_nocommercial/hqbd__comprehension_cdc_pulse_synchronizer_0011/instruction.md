From the given `cdc_pulse_synchronizer` module, identify the block of RTL code where the reset synchronization for the destination clock domain is implemented. Specifically, locate the section of the code that synchronizes the reset signal (`rst_in`) to the destination clock domain (`des_clock`). This code block should implement the reset synchronization in the destination clock domain, as described below. 
 - The reset signal (`rst_in`) is synchronized to the destination clock domain using a two-stage synchronizer to avoid metastability issues. 
 - The asynchronous reset is applied immediately when `rst_in` is HIGH but is made LOW synchronously to the rising edge of the destination clock domain.

Provide the response only in a single code block.