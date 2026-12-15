The given `square_root` module is a combinational design that relies on a bitwise iterative process to determine the square root efficiently. Modify the design to use a sequential approach with a subtraction-based iterative algorithm to compute the square root with the specification given below:

---

#### **Sequential Square Root Algorithm**

The module `square_root_seq` computes the square root of an unsigned integer using a subtraction-based iterative approach. It repeatedly subtracts consecutive odd numbers from the input `num` and counts how many times this can be done before `num` becomes smaller than the current odd number. The process is controlled by a state machine that manages operation sequences and synchronization.

#### **Algorithm Description**

1. **Initialization**:
   - Set the first odd number to 1 and the remainder to the input `num`
   - Set the square root to 0.
2. **Subtraction Loop**:
   - If the current remainder is greater than or equal to the current odd number, subtract the current odd number from the remainder, increment the square root by 1, and update the next odd number by adding 2 to the value.
3. **Termination**:
   - Repeat the subtraction until the remainder becomes less than the current odd number.
4. **Result Output**:
   - Output the calculated square root as the integer square root of `num`.

---

#### **Interface Specifications**

**Parameters**:  
- `WIDTH`: Defines the bit-width of `num` and determines the size of the output `final_root`. The default value is 16. This parameter should be greater than 0 but divisible by 2.

**I/O Ports**:
- **Inputs**:
  - `[WIDTH-1:0] num`: The `WIDTH` bit number for which the square root is to be calculated.  
    - **Behavior**: This input should remain stable throughout the calculation.
  - `clk`: Clock signal (active on the positive edge).  
    - **Behavior**: Synchronizes all operations within the module.
  - `rst`: Reset signal (active high, asynchronous).  
    - **Behavior**: Resets the design to its initial state. When asserted, all outputs are reset to 0, and the state machine transitions to the IDLE state.
  - `start`: Start signal (active high).  
    - **Behavior**: Initiates the calculation. The signal must remain high for at least 1 clock cycle to register the start of the computation.

- **Outputs**:
  - `[WIDTH/2-1:0] final_root`: The calculated square root.  Output width is `WIDTH/2`
    - **Behavior**: The output is valid when `done` is high. It holds its value until the value from the next computation is updated.
  - `done`: Completion signal (active high).  
    - **Behavior**: Goes high after the calculation is complete, indicating that the output `final_root` is valid.

---


#### **Assumptions**

1. **Input Stability**:
   - The `num` input must remain stable while the computation is in progress. It will only be updated for the next input after the `done` signal is asserted.
2. **Start Signal**:
   - The `start` signal must remain high for at least 1 clock cycle to initiate the computation. The next input will be provided after `done` indicates the completion of the previous computation and the `start` signal is asserted again with the new input.
3. **Output Behavior**:
   - The `final_root` output holds its value from the previous computation until the next computation is complete. It is only updated along with `done` signal assertion.

---

#### **State machine Behavior**

1. **IDLE State**:
   - `done` signal is set to zero
   - The module waits for the `start` signal to be asserted.
   - When `start` is received, the intermediate square root value is reset to 0, the first odd number is set to 1, the remainder is updated to the input, and the design transitions to the COMPUTE state.
2. **COMPUTE State**:
   - **Computation**:
           - If the remainder is greater than the current odd number, the module iteratively subtracts odd numbers from the remainder, incrementing the square root value and the next odd number on each clock cycle.
   - **Output assignment**:
           - If the remainder is smaller than the current odd number, the computed square root is assigned to `final_root`.
           - The `done` signal is asserted for 1 clock cycle to indicate completion.
           - The state machine transitions back to the IDLE state.
---

### Example of Module Behavior with `num` = 9

#### Initial Setup
- **Parameters:** Assuming a `WIDTH` of 4 for simplicity.
- **Inputs:** `num = 9`

1. **State `0` (IDLE)**
   - **Action:** Waits for the `start` signal.
   - **Transition:** Upon receiving the `start` signal, the module initializes `remainder` to 9, `odd` to 1 (the first odd number), `square root` to 0, and transitions to State 1 (COMPUTE).

2. **State `1` (COMPUTE)**
   - **Iteration 1:**
     - **Check:** `remainder (9) >= odd (1)`
     - **Action:** Subtracts `odd (1)` from `remainder`, giving `remainder = 8`.
     - **Update:** `odd` is incremented to 3, `square root` is incremented to 1.
   - **Iteration 2:**
     - **Check:** `remainder (8) >= odd (3)`
     - **Action:** Subtracts `odd (3)` from `remainder`, resulting in `remainder = 5`.
     - **Update:** `odd` is incremented to 5, `square root` is incremented to 2.
   - **Iteration 3:**
     - **Check:** `remainder (5) >= odd (5)`
     - **Action:** Subtracts `odd (5)` from `remainder`, resulting in `remainder = 0`.
     - **Update:** `odd` is incremented to 7, `square root` is incremented to 3.
   - **Iteration 4:**
     - **Check:** `remainder (0) < odd (7)`
     - **Action:** Since the `remainder` is less than `odd`, it cannot subtract further so assigns the value of `root (3)` to `final_root`.
     - **Update:** Sets `done` signal to 1 to indicate the computation is complete.
     - **Final Output:** `final_root = 3`, indicating the integer square root of 9 is 3.
     - **Transition:** Moves to the State 0 (IDLE).

---

#### **Test Results for Different Inputs** 

| WIDTH | Test ID        | `num`   | `final_root` | `expected_root` | Latency    | Explanation of Latency                                                      |
|-------|----------------|---------|--------------|-----------------|------------|-----------------------------------------------------------------------------|
| 4     | Maximum Input  | 15      | 3            | 3               | 5 cycles   | Includes 3 iterations + 2 cycles for initialization and output assignment   |
| 16    | Maximum Input  | 65535   | 255          | 255             | 257 cycles | Includes 255 iterations + 2 cycles for initialization and output assignment |
| 4, 16 | Minimum Input  | 0       | 0            | 0               | 2 cycles   | Consistently 2 cycles, as no iteration is needed.                           |

---


## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
