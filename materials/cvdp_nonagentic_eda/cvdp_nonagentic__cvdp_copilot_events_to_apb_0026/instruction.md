Add SystemVerilog Assertions (SVA) to validate the result for the apb_controller module. The testbench should check for the outputs for different operating conditions and sequences, including the handling of multiple simultaneous events (Event A, Event B, and Event C), the appropriate assertion of output signals at the correct time, and the built-in timeout mechanism.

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

#### Assertion Generation: 

1. Setting of `apb_psel_o` and latency validation when the queue is empty: When the queue is empty (`event_list == 0`) and new events are triggered (`select_a_i` or  `select_b_i` or `select_c_i`),  the latency from the event assertion to the first `apb_psel_o` assertion is 3 clock cycles.

2. Setting of `apb_psel_o` and latency validation when the queue is not empty: When the queue is not empty (`event_list != 0`) and the transaction from the previous event has just been completed ( `apb_penable_o` is de-asserted), the latency from the end of the previous event to the `apb_psel_o` assertion for the next event in the queue is 1 clock cycles.    

4. Setting of `apb_psel_o` and latency validation when the queue is empty and another one of the events has already been latched: When the queue is empty (`event_list` is equal to 0 ), and the transaction from the previous event has just been completed (`apb_penable_o` is de-asserted),  but another of the events has already been latched (`select_a_pulse` or  `select_b_pulse` or `select_c_pulse`),  the latency from the end of the previous event to the `apb_psel_o` assertion is 2 clock cycles.   
 
5. Setting of `apb_penable_o`: When `apb_psel_o` is set, the `apb_penable_o` is asserted 1 clock cycle after the `apb_psel_o`.

6. The setting of `apb_pwrite_o`: When `apb_psel_o` is set, the `apb_pwrite_o` is also asserted in the same cycle. 

7. Maximum timeout for `apb_pready_i`: When `apb_penable_o` is asserted for an event, `apb_pready_i` must be asserted within 15 clock cycles to complete the transaction. If `apb_pready_i` remains low for 15 cycles, both `apb_psel_o` and `apb_penable_o` must be de-asserted before for next event to begin.

8. Checking of the priority of events which follows A > B > C based on if the event is selected: If all three events (`select_a_i`, `select_b_i`, `select_c_i`) are selected and the queue is empty (`event_list == 0`), `apb_paddr_o` must be set to `addr_a_i` after 3 clock cycles, ensuring event A has the highest priority. If only events B and C are selected and the queue is empty, `apb_paddr_o` must be set to `addr_b_i` after 3 clock cycles, confirming event B takes priority over event C.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
