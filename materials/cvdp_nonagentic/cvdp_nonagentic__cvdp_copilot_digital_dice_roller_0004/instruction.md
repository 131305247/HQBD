Modify a `digital_dice_roller` to support rolling multiple dices simultaneously. The updated design should include the following specifications:

##

### Design Specifications

**Parameters:**
1. `DICE_MAX`:
    - Specifies the maximum value each dice can roll. Default: 6 (for a standard 6-sided dice).
2. `BIT_WIDTH`:
    - Dynamically calculated as $clog2(`DICE_MAX`) + 1.
    - Specifies the number of bits required to represent the range [1, `DICE_MAX`].
3. `NUM_DICE`:
    - Specifies the number of dice to roll simultaneously. Default: 2.
    
**Input Signals:**

1. `clk`:
    - System clock signal that drives FSM transitions and counter updates on Positive edge.
2. `reset` (Active `LOW`):
    - Asynchronous reset signal.
    - When `LOW`, resets all dice counters and transitions the FSM to the `IDLE` state.
3. `button`:
    - A control signal:
      - When `HIGH`: The FSM transitions to the `ROLLING` state, and dice values are updated independently.
      - When `LOW`: The FSM transitions to the `IDLE` state, and the last rolled dice values are latched.

**Output Signal:**
1. `dice_values`:
    - Defined as [(`NUM_DICE` * `BIT_WIDTH`) - 1:0].
    - Represents the values of all dice as a flattened array.
    - Each dice value occupies a `BIT_WIDTH` segment, allowing compact representation.



### **Functional Requirements:**
##
  -  **FSM Logic:**
   1. State Encoding:
      -  The FSM has two states:
        - `IDLE`: Dice values remain constant.
        - `ROLLING`: Dice values are updated based on LFSR randomization.
   2. Transitions:
      - `IDLE` → `ROLLING`: Occurs when button is `HIGH`.
      - `ROLLING` → `IDLE`: Occurs when button is `LOW`.
 ##
 
  - **Counter Logic:**
   1. Initialization:
      - During `reset`, all dice counters are set to 1.
      - A unique random seed is assigned to each dice for independent behavior.
   2. Rolling State:
      - During the `ROLLING` state, counters for each dice are updated independently using LFSR-based randomization.
      - Randomization ensures diverse values for each dice, avoiding predictable sequences.
   3. Dice Value Range:
      - The dice values are constrained to the range [1, `DICE_MAX`].
   4. LFSR Polynomial:
      - A 16-bit LFSR is used for randomization.
      - The LFSR follows the polynomial x<sup>16</sup> + x<sup>5</sup> + x<sup>4</sup> + x<sup>3</sup> + 1 under Fibonacci configuration
      - Implementation:
        - Random seeds are updated independently for each dice.
        - Seed Initialization:
          - Each dice is assigned a unique 16-bit seed during reset. For example:
            - Dice 1: random_seed[0] = 1.
            - Dice 2: random_seed[1] = 2. 
            - Dice 3: random_seed[2] = 3.
          - Example:
            - **Initialization:** 
            
| Dice Value | initaial Seed(Random seed[i]) |
|------------|-------------------------------|
| Dice 1     | 0000000000000001              |
| Dice 2     | 0000000000000010              |
| Dice 3     | 0000000000000011              |

        
   - **After Rolling:**
              At each clock cycle, the LFSR shifts the seed and updates it based on the feedback logic:

| Dice Value | Dice 1 Seed(Random seed[i]) | Dice 2 Seed(Random seed[i]) | Dice 3 Seed(Random seed[i]) |
|------------|-----------------------------|-----------------------------|-----------------------------|
| Dice 1     | 0000000000000011            | 0000000000000101            | 0000000000000111            |
| Dice 2     | 0000000000000110            | 0000000000001010            | 0000000000001110            |
| Dice 3     | 0000000000001100            | 0000000000010100            | 0000000000011100            |
   5. Output Calculation:
      - The random seed is used to generate dice values:
        - `counters[i]` <= (`random_seed[i]` % `DICE_MAX`) + 1.
##

  -  **Flattened Output Logic**
  1. Representation:
    - The `dice_values` output is a flattened 1D array representing all dice values.
    - Each dice value occupies a `BIT_WIDTH` segment.
  2. Latching:
    - When the FSM transitions to `IDLE`, the current dice counter values are latched into `dice_values`.
  3. Example Mapping:

      - For `NUM_DICE = 2` and `BIT_WIDTH = 3`:
        - Dice 1 = `dice_values[5:3]`.
        - Dice 2 = `dice_values[2:0]`.
##
  - **Reset Behavior:**
   1. Signal Behavior:
      - When `reset` is asserted (`LOW`), all dice counters are `reset` to 1, and the FSM transitions to `IDLE`.
   2. Initialization:
      - Random seeds for each dice are initialized to unique values during `reset`.

##
### Example operation
  - `NUM_DICE` = 2 
  - `DICE_MAX` =6

| clk cycle | reset | button | state   | counter 1 | counter 2 | dice_value |
|-----------|-------|--------|---------|-----------|-----------|------------|
| 1         | 0     | 0      | IDLE    | 1         | 1         | 000_000    |
| 2         | 1     | 0      | IDLE    | 1         | 1         | 000_000    |
| 3         | 1     | 1      | ROLLING | 4         | 5         | 000_000    |
| 4         | 1     | 1      | ROLLING | 6         | 2         | 000_000    |
| 5         | 1     | 1      | ROLLING | 5         | 4         | 000_000    |
| 6         | 1     | 0      | IDLE    | 5         | 4         | 101_100    |

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
