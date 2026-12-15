Modify the existing SystemVerilog testbench (`tb_edma.sv`) located in the `/code/verif` folder to incorporate checker functionality for verifying the Enhanced DMA (EDMA) module (`edma.sv`) against its design specification. The provided testbench already includes stimulus generation for multiple test scenarios. Add verification checks for each test case as follows:

## Test 1: Slave Passthrough
- Functionality: Verify a basic slave passthrough of the packet.
- Checker: Confirm `access_out` asserts correctly, and verify the passthrough packet (`packet_out`) differs from the input packet (`packet_in`). Report an error if `packet_out` matches `packet_in`.

## Test 2: Security Violation
- Functionality: Induce a security violation by setting secure regions incorrectly.
- Checker: Verify that the interrupt (`irq`) is asserted upon violation. Report an error if `irq` remains deasserted.

## Test 3: Single Manual Transfer
- Functionality: Test a single-step DMA transfer.
- Checker: Use the task to confirm that the generated `packet_out` matches exactly the expected DMA transaction packet (`Write=1'b0, Datamode=2'b10, Ctrlmode=5'h1, Dstaddr=32'd9, Data=32'd99, Srcaddr=32'd7`). Report an error if there is a mismatch.

## Test 4: Chain Mode Continuous Transfers
- Functionality: Validate DMA engine's continuous transfers in chaining mode.
- Checker: Sequentially verify four back-to-back DMA transactions using the task, ensuring each `packet_out` matches the expected address sequence.
  - Write=1'b0, Datamode=2'b00, Ctrlmode=5'd0, Dstaddr=32'd20, Data=32'd0, Srcaddr=32'd0
  - Write=1'b0, Datamode=2'b00, Ctrlmode=5'd0, Dstaddr=32'd21, Data=32'd0, Srcaddr=32'd0
  - Write=1'b0, Datamode=2'b00, Ctrlmode=5'd0, Dstaddr=32'd22, Data=32'd0, Srcaddr=32'd0
  - Write=1'b0, Datamode=2'b00, Ctrlmode=5'd0, Dstaddr=32'd23, Data=32'd0, Srcaddr=32'd0
Report an error for any incorrect packet.

## Test 5: Register-Fetch Interface
- Functionality: Force the DMA FSM into fetch mode and observe fetch requests.
- Checker: Verify the DMA generates correct fetch-type packets (`datamode=2'b11, write=0`) during register fetch cycles. Report a failure if the fetched packets differ from the specification.

## Test 6: Back-pressure Stall
- Functionality: Check DMA response under back-pressure conditions (`wait_in` asserted).
- Checker: Ensure the DMA transaction completes correctly after `wait_in` is released, and verify the correctness of `packet_out` using the task with the expected packet (`Write=1'b0, Datamode=2'b10, Ctrlmode=5'h1, Dstaddr=32'd15, Data=32'd99, Srcaddr=32'd7`). Flag mismatches or timing errors.

## Test 7: Security Recovery & Safe Transfer
- Functionality: Disable security checks and verify safe DMA operation.
- Checker: Confirm that `irq` remains deasserted after disabling security and use the task to verify correct DMA packet generation with the expected packet (`Write=1'b0, Datamode=2'b10, Ctrlmode=5'h1, Dstaddr=32'd0, Data=32'd99, Srcaddr=32'd7`). Report an error if `irq` incorrectly asserts or packets mismatch.

## Test 8: 2D Multidimensional Transfers
- Functionality: Test nested inner and outer loops (2D transfer).
- Checker: Use expect_transfer to verify correct `packet_out` values for inner/outer strides, checking the exact sequence and proper stride handling. Expected sequence:
  - Write=1'b0, Datamode=2'b00, Ctrlmode=5'd0, Dstaddr=32'd200, Data=32'd0, Srcaddr=32'd0
  - Write=1'b0, Datamode=2'b00, Ctrlmode=5'd0, Dstaddr=32'd201, Data=32'd0, Srcaddr=32'd0
  - Write=1'b0, Datamode=2'b00, Ctrlmode=5'd0, Dstaddr=32'd202, Data=32'd0, Srcaddr=32'd0
  - Write=1'b0, Datamode=2'b00, Ctrlmode=5'd0, Dstaddr=32'd204, Data=32'd0, Srcaddr=32'd0
  - Write=1'b0, Datamode=2'b00, Ctrlmode=5'd0, Dstaddr=32'd205, Data=32'd0, Srcaddr=32'd0
  - Write=1'b0, Datamode=2'b00, Ctrlmode=5'd0, Dstaddr=32'd206, Data=32'd0, Srcaddr=32'd0 
Report errors for mismatches.

## Test 9: Descriptor Chaining via Fetch
- Functionality: Test DMA descriptor fetch logic in chaining (ring) mode.
- Checker: Confirm the DMA fetches descriptors correctly via `reg_access_out` and initiates subsequent DMA transactions correctly. Verify subsequent packets using the task with the expected descriptor to fetch packets. 
  - Write=1'b0, Datamode=2'b00, Ctrlmode=5'd0, Dstaddr=32'd0, Data=32'd0, Srcaddr=32'd0
Report an error for incorrect descriptor packets.

## Test 10: Status-Register Readback via Fetch
- Functionality: Verify status register readback logic through descriptor fetch.
- Checker: Confirm that `reg_packet_out` contains correct status fields after writing to status registers. Expected packet:
  - Write=1'b0, Datamode=2'b11, Ctrlmode=5'd7, Dstaddr=32'd7, Data=32'h12340007, Srcaddr=32'd0
Report an error if the readback status mismatches expected values.

## Explanation of the Task:

- Use the task to verify DMA transactions. The task compares the observed output packet (`packet_out`) with the expected packet. If a mismatch occurs, it reports an error, clearly indicating the difference along with the simulation timestamp. If packets match, it prints a confirmation message displaying the matched packet at the current simulation time.

Provide the modified testbench file with integrated checker functionality in the same `/code/verif` folder.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
