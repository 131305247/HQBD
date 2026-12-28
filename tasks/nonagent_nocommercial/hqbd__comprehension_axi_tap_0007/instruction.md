Identify the two blocks of code in the axi_tap_tb testbench that route and verify the expected values for the AXI4-Lite transactions based on the address decoding and the corresponding input signals (AW, W, AR, R) in the AXI4-Lite protocol.

**Objective:**  
Verify the correctness of the AXI4-Lite TAP module in routing AXI4-Lite transactions to the appropriate interfaces based on address decoding and protocol compliance. Ensure the DUT handles transactions across both the default and peripheral interfaces, supports backpressure, and correctly manages transaction states.

**Test Steps:**

1. **Generate AXI4-Lite Transactions:**
   - Simulate read and write transactions with various address and data values.
   - Test transactions targeting both default and peripheral address ranges.

2. **Address Decoding Verification:**
   - Verify that transactions are routed to the correct interfaces based on address decoding.
   - Ensure that the peripheral interface is correctly selected for its assigned address range, while the default interface handles other transactions.

3. **Transaction Verification:**
   - Compare the data read or written by the DUT with the expected values for each transaction.
   - Ensure that the transaction response (R/B channels) matches the expected output.

**Expected Outcome:**
- The AXI4-Lite TAP module routes transactions to the correct interface (default or peripheral) based on address ranges.
- Data written and read via AXI4-Lite matches expected values.
- Backpressure and transaction state handling conform to AXI4-Lite protocol.
- All edge cases and transaction mode transitions are correctly handled

Only give code snippets in the response.