Modify the given SystemVerilog testbench named `tb_apb_controller` to add checker logic that validates the result for the `apb_controller` module. The testbench should check for the outputs for different operating conditions and sequences, including the handling of multiple simultaneous events (Event A, Event B, and Event C), proper prioritization, and the built-in timeout mechanism. The stimulus is already provided in the testbench, and the modification should update it to add the necessary checkers.

---

### Module Overview

The `apb_controller` is an Advanced Peripheral Bus (APB) write controller that manages write transactions triggered by three independent events (A, B, and C). Each event carries its 32-bit address and 32-bit data input. The controller follows the APB protocol with a three-phase state machine consisting of **IDLE**, **SETUP**, and **ACCESS** phases. Events are triggered by  `select_a_i`, `select_b_i`, and `select_c_i` signals for events A, B, and C, respectively. Additionally, it implements a timeout mechanism to prevent indefinite stalling if the peripheral fails to respond within a specified period. It supports multiple event queuing and prioritization, ensuring that events are processed in order while dynamically adjusting their priority based on previous transactions.

---

#### Inputs:
- **`clk`**: System clock. The design is synchronized to the positive edge of this clock.
- **`reset_n`**: Active-low asynchronous reset signal that resets the controller to the `IDLE` state, clears the timeout counter, and sets all registers and outputs to 0.
- **`select_a_i`**: Active-high control signal to initiate a transaction for Event A.
- **`select_b_i`**: Active-high control signal to initiate a transaction for Event B.
- **`select_c_i`**: Active-high control signal to initiate a transaction for Event C.
- **`addr_a_i [31:0]`**: Address input for Event A.
- **`data_a_i [31:0]`**: Data input for Event A.
- **`addr_b_i [31:0]`**: Address input for Event B.
- **`data_b_i [31:0]`**: Data input for Event B.
- **`addr_c_i [31:0]`**: Address input for Event C.
- **`data_c_i [31:0]`**: Data input for Event C.
- **`apb_pready_i`**:  Ready signal from the peripheral, active high. It indicates when the peripheral is ready to complete the transaction. The controller checks this signal in the `ACCESS` phase to determine transaction completion.

#### Outputs:
- **`apb_psel_o`**: An active-high signal, asserted during `SETUP`, to select the peripheral for an APB transaction.
- **`apb_penable_o`**: An active-high signal, asserted during the `ACCESS` phase, indicating the transaction is in progress.
- **`apb_pwrite_o`**: An active-high signal indicating a write operation, asserted during the `SETUP` and maintained in the `ACCESS` phase.
- **`apb_paddr_o [31:0]`**: 32-bit address output for the transaction, determined by the selected event's address input (`addr_a_i`, `addr_b_i`, or `addr_c_i`). Defaults to 0 in the `IDLE` state.
- **`apb_pwdata_o [31:0]`**: 32-bit data output for the write operation, based on the selected event's data input (`data_a_i`, `data_b_i`, or `data_c_i`). Defaults to 0 in the `IDLE` state.

### Multiple Simultaneous Behaviour Handling:

#### **1. Event Queuing**
- The module can track multiple simultaneous events (`select_a_i`, `select_b_i`, `select_c_i`) in an event queue. 
- Once a transaction for a higher-priority event is granted, it should get the lowest priority if triggered again before the queue is emptied.

#### **2. Event Processing**
- The module processes **one event at a time** from the queue.
- After completing an event's APB transaction, it is removed from the queue, and then the module proceeds to the next event. This requires evaluating the event queue to determine the next event to process and to enable APB transaction (asserting `apb_psel_o` to 1) when an event is available. 

#### Transaction Flow and Timing:

The transactions follow a three-state flow:

1. **IDLE**:
     - If multiple select signals are asserted simultaneously, the controller prioritizes them as `select_a_i` (highest priority), followed by `select_b_i`, and then `select_c_i` (lowest priority).
     - It evaluates the event queue to determine the next event to process.
     - Transitions to the `SETUP` state when an event is available.
     - The **IDLE** phase lasts for one clock cycle when the queue is not empty. 
     - The default state is **IDLE** state, which it enters after a reset and remains in when no transactions are active   

2. **SETUP**:
   - After the **IDLE** phase, the controller transitions to the **SETUP** phase.
   - In the **SETUP** phase the controller asserts `apb_psel_o`, and `apb_pwrite_o` and set up `apb_paddr_o` and `apb_pwdata_o` with the selected address and data.
   - In this phase, `apb_penable_o` remains de-asserted.
   - The **SETUP** phase lasts for one clock cycle.

3. **ACCESS**:
   - After the **SETUP** phase, the controller transitions to the **ACCESS** phase.
   - In **ACCESS**, `apb_penable_o` is asserted high to signal that the data transfer is in progress.
   - The controller remains in this phase, waiting for `apb_pready_i` from the peripheral to be asserted high.
   - In **ACCESS** phase, the signals `apb_psel_o`, `apb_pwrite_o`, `apb_paddr_o`, and `apb_pwdata_o` must remain stable.
   - **Write Transfer with Wait**: If `apb_pready_i` is delayed, the controller stays in **ACCESS** until `apb_pready_i` goes high.
   - **Write Transfer without Wait**: If  `apb_pready_i` goes high in the same clock cycle that the controller enters the **ACCESS** phase, the controller completes the transaction within the same cycle.
   - **Timeout Mechanism**:
       - In the **ACCESS** phase, a 4-bit timeout counter increments each clock cycle if `apb_pready_i` remains low.
       - If `apb_pready_i` is not asserted within 15 cycles after entering the **ACCESS** state, the timeout counter resets the controller to the **IDLE** state and sets all outputs to 0 at the next positive edge, effectively aborting the transaction and preventing indefinite stalling.
       - The timeout counter resets to zero after a successful transaction or when the controller returns to the **IDLE** state.
   - After a successful transaction (when `apb_pready_i` is asserted), the controller returns to the **IDLE** state, with both `apb_psel_o` and `apb_penable_o` getting deasserted.
   - The design returns to the IDLE state after the APB transaction of a specific event gets completed (timeout or assertion of `apb_pready_i` to 1) to process the next event in the queue in case of multiple simultaneous events and the queue is not empty. If the queue is empty, a new transaction can only start when a select signal (`select_a_i`, `select_b_i`, or `select_c_i`) is asserted and both `apb_psel_o` and `apb_penable_o` are low, ensuring only one transaction occurs at a time. 


### Total Latency for the Transaction:

- **Minimum Latency**: From the triggering of an event when the queue is empty, the latency from the event assertion to the `apb_psel_o` assertion is **3 clock cycles**. (1 cycle each for latching the event signal, updating the queue, and asserting `apb_psel_o` for the triggered event).
- However, when the queue is not empty,  the latency for the `apb_psel_o` assertion for the next event to be processed is **1 clock cycle** after completing the first transaction (after de-assertion of all output signals from the previous transaction) because latching the event and updating the queue is already completed. 
- When an input is reasserted after the completion of its previous APB transaction, while the last event in the queue has just started, the latency for asserting `apb_psel_o` for the next event to be processed is 2. This is because the event signal is latched previously (at trigger) and only updating the queue and asserting `apb_psel_o` is required. 
- Signals `apb_pwrite_o`, `apb_paddr_o` and `apb_pwdata_o` are asserted in **SETUP** phase along with `apb_psel_o` and thus have similar latency as `apb_psel_o`.
- Signal `apb_penable_o` takes one additional clock cycle than `apb_psel_o` as ` apb_penable_o` is asserted one clock cycle later (in the **ACCESS** state). 
- When the event queue is not empty, each STATE requires one cycle except if `apb_pready_i` is delayed, additional cycles are spent in the `ACCESS` state until the peripheral is ready or a timeout occurs
- After an APB Transaction is completed, it takes 1 cycle to de-assert signals and to return to `IDLE`.

### Constraints:
- Assume that event signals `select_a_i`, `select_b_i`, and `select_c_i` are pulse signals high for one clock cycle and are synchronous to the clock. 
- Assume that input data and addresses will be stable inputs when the events are triggered.
- If multiple events are triggered simultaneously, the highest-priority event will be processed first, followed by the other events based on their priority.
- If any event (`select_a_i`, `select_b_i`, `select_c_i`) is asserted, the same input will not reassert until at least one clock cycle after its previous APB transaction is completed. Once the previous event from a specific input is completed, the next event from the same input can trigger at any time and will be added to the queue for execution after all previously queued events

---

### Testbench Requirements:

1. #### Device Under Test (DUT)

   - **Module Instance**: The  `apb_controller` module is already instantiated as `dut`, with all input and output signals connected for testing.

2. #### Existing Input Generation

   - **Clock and Reset**:
      - Testbench generates a continuous `clk` signal.
      - It drives an active-low asynchronous reset signal to initialize the `dut` in the **IDLE** state.

   - **Event Triggering and Priority**:
      - A pulse stimuli that is one clock cycle wide are generated for the event select inputs (`select_a_i`, `select_b_i`, and `select_c_i`).
      - The testbench generates random stimuli for different scenarios, including simultaneous assertion of multiple event signals (for internal prioritization) and isolated single-event activations (for one event at a time).
      - The stimuli for the 32-bit address and data signals for each event (`addr_a_i`, `data_a_i`, `addr_b_i`, `data_b_i`, `addr_c_i`, and `data_c_i`) with fixed or varying values are also taken into consideration for stimulus generation in the testbench.
      - When the event queue is not empty, a different random event select input is triggered after the  APB transaction of the same event has been processed to check the priority pattern of the module, as mentioned in its specification. 
      - The stimuli of the `apb_pready_i` input are generated for two conditions:
          - When `apb_pready_i` is asserted quickly (immediate response) to mimic minimum transaction latency.
          - When `apb_pready_i` is delayed, causing the `dut` to remain longer in the **ACCESS** state and eventually leading to the timeout mechanism.

3. #### Validation
   - **Latency of output signals**: `apb_psel_o`, `apb_pwrite_o`, `apb_penable_o`, `apb_addr_o`, `apb_data_o`
       - The latency of the signals - `apb_psel_o`, `apb_pwrite_o`, `apb_addr_o`, and `apb_data_o` must be validated against the expected latency which is equal to 3 clock cycles for the first event in the event queue (just after the events are triggered) and 1 clock cycle for the rest of the events in the queue. All of these output signals are changed at the same time except `apb_penable_o`, which is asserted one clock cycle after the assertion of `apb_psel_o`, `apb_pwrite_o`, `apb_addr_o`, and `apb_data_o`.
       - The total latency from triggering of an event to the point when the `apb_ready_i` is asserted/ timeout occurs must be verified against the expected latency, which is equal to
           - For first event: 3 ( `abp_psel_o` assertion) + 1 (`apb_penable_o` assertion) + total delay in asserting the `apb_ready_i`. 
           - For subsequent events in the queue: 1 ( `abp_psel_o` assertion) + 1 (`apb_penable_o` assertion) + total delay in asserting the `apb_ready_i`.
           - The maximum latency is when the timeout occurs, which is equal to 4 + 15(timeout). 
       - The latency and priority for corner cases must be validated. (Eg: retriggering of an event when the last event in the queue has just started) to validate for the change in the latency from the normal scenario due to the previous latching of the retriggered event (2 clock cycles from the previous event completion to `abp_psel_o` assertion for the retriggered event). 
   - **Priority of the events**: It is required to check if the module `apb_controller` follows the priority as `A, B, C` when multiple simultaneous events are triggered. In the case when the retriggering of specific input takes place when its transaction has been completed and during the ongoing transaction for other events, the testbench must be able to check that the priority is still maintained and the retriggered input is processed after all the events present in the queue are processed. 

###  Simulation Control
  - Execute the test cases using procedural blocks, monitoring the process with appropriate delays and synchronization methods.
  - Use `$display` for logging results and `$error` for mismatches to facilitate debugging.

### Test Procedure

1. Initialization and Reset: Apply an initial reset to the DUT before starting the test sequence and also after some transactions have been processed
2. Provide the given set of test cases as inputs to the design: Different sets of test cases include random addresses and data values and random simultaneous/single stimulation of events.
3. Implement the reference priority detection of the events based on different input stimuli.
4. Validate the latency calculated against the expected latency mentioned in the description of the module `apb_controller` for different input scenarios. 

## Deliverables
Provide a **complete SystemVerilog testbench** that effectively used the stimulus given and verifies the `apb_controller` module's functionality to manage write transactions triggered by three independent events (A, B, and C). 

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
