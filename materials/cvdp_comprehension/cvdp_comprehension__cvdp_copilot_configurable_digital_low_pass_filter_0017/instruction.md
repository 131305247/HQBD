From the given `fsm_linear_reg.sv` module, identify the RTL code blocks that implement the following functionalities:

1. The FSM should transition from the IDLE state to the COMPUTE state only when start = 1.
2. During the IDLE state, the outputs **result1**, **result2**, and **done** must be zero. However, in the **COMPUTE** state, **result1** and **result2** receive the computed values, and **done** must remain zero. In the DONE state, the output **done** must be 1, while **result1** and **result2** should remain unchanged.

Provide the response in two separate code blocks