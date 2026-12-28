Can you add immediate assertions in the RTL design of the `password_generator` module to ensure its correct functionality during simulation? The assertions should cover key aspects of the password generation process, ensuring that the generated characters are valid and properly packed into the output (`password`).

___
### Key Assertions
##
**1. Password Character Validity**
  - **Condition:**
  Each generated password character must be within the valid ASCII printable range:
    - Lowercase letters (`a-z`): 97–122
    - Uppercase letters (`A-Z`): 65–90
    - Special characters (`! to /`): 33–46
    - Numeric characters (`0–9`): 48–57

  - **Assertion:**
    - Check that each `char_array[i]` falls within one of these valid ASCII ranges.

  - **Error Message:**
    - The display message should include the simulation time (`$time`), the index of the invalid character, and the actual ASCII value.

**2. Reset Behavior**
  - Condition:
    - During reset, all values in `char_array` should be initialized to `0`.
  - Assertion:
    - Ensure `char_array[i] == 8'h00` for all positions when reset is high.
  - Error Message:
    - If any value is non-zero during reset, the assertion should indicate the failing index and value.

**3. Functionality:**
  - `Configurable Length`: Generates a password of user-defined length (`WIDTH`).
  - `Character Categories`: Uses lowercase, uppercase, special, and numeric characters.
  - `Randomization Logic`: Implements a counter-based algorithm for character variability.
  - `Efficient Packing`: Stores the password as a single packed output vector.
  - `Reset Handling`: Clears the password and resets the counter when reset is asserted.
  - `Ensures Validity`: Ensures all characters fall within printable ASCII range (33–126).

___
### Interface
##
**PARAMETER**
  - `WIDTH`: Configurable password length defining the number of characters in the generated password(Default 4).

**INPUTS**
  - `clk`: System clock used to synchronize character generation and password updates on a positive edge of the clock.
  - `reset`: Active-high Asynchronous reset signal that clears the password and counter.

  
**OUTPUT**
  - `password`: Packed 8-bit per character output containing the final generated password, combining sequentially generated characters.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
