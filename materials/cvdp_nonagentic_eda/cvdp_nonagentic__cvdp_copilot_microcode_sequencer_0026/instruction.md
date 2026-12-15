Can you add immediate assertions in the RTL design of the microcode sequencer (`microcode_sequencer`) to ensure its correct functionality during simulation? The assertions should cover various key aspects of the microcode sequencer's operations such as preventing push operation when the stack is full, ensuring data output is zero when a soft reset from the `instruction_decoder` submodule is asserted LOGIC HIGH, ensuring output carry of program incrementer is zero irrespective of its input carry, etc. These assertions should fail when any one of the following conditions fails:

1. **stack_push_prevent_full** :
      - Ensures that a push operation of the `lifo_stack` submodule is not attempted when the stack is full.
2. **reset_data_output_to_zero**:
      - Verifies that the data output (`d_out`) is reset to 4'b0000 when the reset signal (`rst_w`) from the `instruction_decoder` submodule is asserted LOGIC HIGH.
3. **carry_out_zero_when_input_zero** :
      - Checks that the `c_inc_out`  of the `program_counter` submodule is 0 when its `c_inc_in` is 0 or 1.
4. **output_enable_zero_when_cc_zero** :
      - Ensures the output enable signal of the  (`out_ce_w`) `result_register` submodule is 0 when the condition code (`cc`) is 0.
5. **stack_mux_select_for_instr_01110** :
      - Verifies that `stack_mux_sel_w` of the `stack_pointer` submodule is set to 1 when `ien` is 0 and `instr_in` is `5'b01110`.
6. **a_mux_select_for_instr_opcodes** :
      - Validates that `a_mux_sel_w` of `microcode_arithmetic` submodule is set to 2'b10 when `ien` is 0 and` instr_in` matches one of the specified opcodes(`instr_in == 5'b01110` || `instr_in == 5'b01011` || `instr_in == 5'b00001` || `instr_in == 5'b00000`).
7. **auxiliary_register_mux_select_zero_when_cc_zero**:
      - Ensures that the `rsel_w` of the `microcode_arithmetic` submodule is 0 when condition code (`cc`) is 0.
8. **b_mux_select_for_instr_opcodes**:
      - Verifies that `b_mux_sel_w`  of `microcode_arithmetic` submodule is set to 2'b10 when `ien` is 0 and `instr_in` matches one of the specified opcodes(`instr_in == 5'b00000` || `instr_in == 5'b00010` || `instr_in == 5'b00011`).
9. **valid_aux_register_chip_enable**:
     - Ensures that the auxiliary register chip enable (`rce_w`)  of the `microcode_arithmetic` submodule is either 0 or 1.
10. **valid_stack_write_enable**:
     - Verifies that the stack write enable signal (`stack_we_w`) of the `lifo_stack` submodule is either 0 or 1.

Following should be the interface of the RTL design of the microcode_sequencer module named `microcode_sequencer`.
## Interface:
### Inputs:
- `clk`(1-bit): The positive edge-triggered clock signal required for the sequential components.
- `c_n_in`(1-bit): Carry-in signal for the ripple carry adder.
- `c_inc_in`(1-bit): Carry-in for the program counter incrementer.
- `r_en`(1-bit): ACTIVE LOW auxiliary register enable signal.
- `cc`(1-bit): ACTIVE LOW condition code input for instruction decoding.
- `ien`(1-bit): ACTIVE LOW instruction enable signal.
- `d_in`(4-bit , [3:0]): A 4-bit data input bus.
- `instr_in`(5-bit, [4:0]): A 5-bit opcode representing the instruction.
- `oen`(1-bit): ACTIVE LOW output enable for the data output path.

### Outputs:
- `d_out`(4-bit,[3:0]): A 4-bit address output bus.
- `c_n_out`(1-bit): Carry-out signal from the ripple carry adder. LOGIC HIGH in this signal indicates the presence of carry.
- `c_inc_out`(1-bit): Carry-out signal from the program counter incremented. LOGIC HIGH in this signal indicates the presence of carry.
- `full`(1-bit): ACTIVE HIGH signal indicates if the Last In First Out (LIFO) stack is full.
- `empty`(1-bit): ACTIVE HIGH signal indicates if the LIFO stack is empty.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
