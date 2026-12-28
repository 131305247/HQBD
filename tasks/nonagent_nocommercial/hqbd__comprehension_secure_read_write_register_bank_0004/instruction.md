From the given `secure_read_write_register_bank.v` code, identify the specific FSM logic code block (including the `case` branches and condition checks) that implement the following behavior: transitioning the unlock state machine from `p_STATE_LOCKED` to `p_STATE_UNLOCK_STEP1` when a write to address `0` provides the correct unlock code `p_unlock_code_0`; advancing from `p_STATE_UNLOCK_STEP1` to `p_STATE_UNLOCKED` when a subsequent write to address `1` matches `p_unlock_code_1`; and reverting from `p_STATE_UNLOCK_STEP1` back to `p_STATE_LOCKED` if a write operation is attempted to any other address or with a data value that does not match `p_unlock_code_1`.



