I have the RTL modules `arbiter.sv`, and `axis_switch.sv` located in the `code/src` directory. Please modify the module by adding SystemVerilog Assertions (SVA) appropriately in `arbiter.sv` and `axis_switch.sv` modules to verify the correct protocol behavior, internal arbitration, and interface handshake guarantees. The assertions should check the following conditions:

**1. grant_onehot_assertion:** Ensures the `grant` signal is either zero or one-hot, preventing multiple simultaneous grants in a single cycle.

**2. grant_valid_nonzero_assertion:** Verifies that when `grant_valid` is asserted, the `grant` vector is non-zero, indicating a valid active grant.

**3. grant_matches_encoded_assertion:** Checks that when `grant_valid` is high, the one-hot grant signal matches the binary encoded value `grant_encoded`.

**4. m_axis_output_valid_ready_assertion:** Checks that when `m_axis_tvalid` is asserted for any output port, `m_axis_tready` is also asserted in the next cycle, confirming a valid handshake is expected.

**5. fairness_assertion:** Guarantees that whenever any `s_axis_tvalid` signal is asserted, eventually at least one output `m_axis_tvalid` will also assert, ensuring no starvation occurs.

**6. reset_valid_deasserted_assertion:** Verifies that all `m_axis_tvalid` signals are low during or immediately after reset, confirming correct reset behavior.

**7. s_axis_handshake_assertion:** For each input port, asserts that if `s_axis_tvalid` is HIGH, then `s_axis_tready` must also be HIGH, ensuring a valid transfer can occur.

**8. m_axis_handshake_assertion:** For each output port, asserts that if `m_axis_tvalid` is HIGH, then `m_axis_tready` must also be HIGH, ensuring that the data is accepted by the downstream module.

**9. valid_dest_mapping_assertion:** Checks that for any input port asserting tvalid, a valid output port exists for the specified tdest, based on routing configuration (`M_BASE`, `M_TOP`, `M_CONNECT`). Ensures no data is routed to undefined or invalid destinations.

If any of these conditions are violated during simulation, an appropriate error message should be displayed.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
