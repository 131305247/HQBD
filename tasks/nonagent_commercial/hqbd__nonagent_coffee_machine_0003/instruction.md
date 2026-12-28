Add **SystemVerilog Assertions (SVA)** to validate the behavior of the `coffee_machine` module. The assertions should ensure correct reset behavior, proper operation sequencing, and correct output conditions based on the input signals.

## **RTL Design Overview**  
The `coffee_machine` module implements a **state-based coffee brewing system** that processes input commands and sensor data to control the coffee-making process. It takes parameters for operation delays and bean selection and generates output signals to control different steps of coffee preparation.

### **Key Components of the Module**
- **`clk`**: Clock signal, synchronizing operations.
- **`rst_async_n`**: Asynchronous active-low reset.
- **`i_operation_sel`**: Defines the operation to be performed (grinding, heating, pouring, etc.).
- **`i_start`**: Start signal initiating the coffee-making process.
- **`i_sensor`**: Sensor data input for monitoring machine status.
- **`i_grind_delay`**: Configures the delay of the GRIND operation.
- **`i_heat_delay`**: Configures the delay of the HEAT operation.
- **`i_pour_delay`**: Configures the delay of the POUR operation.
- **`i_bean_sel`**: Selects which bean to use.
- **`o_bean_sel`**: Output representing the selected bean type for grinding.
- **`o_grind_beans`**: Output signal controlling bean grinding.
- **`o_use_powder`**: Output signal for using pre-ground powder instead of beans.
- **`o_heat_water`**: Output controlling the water heating process.
- **`o_pour_coffee`**: Output controlling the water pouring process.
- **`o_error`**: Error output. Indicates an error either during the operation or prior to its start.
- **`state_ff`**: Tracks the current state of the internal FSM.
- **`state_nx`**: Tracks the next state of the internal FSM.

## **Assertion Details**  
The assertions should verify the following conditions:

1. **Reset Behavior:**
  - When `rst_async_n` is asserted (goes low), all output control signals (`o_bean_sel`, `o_grind_beans`, `o_use_powder`, `o_heat_water`, `o_pour_coffee`) and the internal FSM `state_ff` must be reset to `0` immediately.

2. **State Number of Cycles Tracking:**
  - When entering _BEAN_SEL_ state, the FSM must stay in it for `SEL_CYCLES` cycles. (SEL_CYCLES is an internal parameter, set to 3).
  - When entering _POWDER_ state, the FSM must stay in it for `POWDER_CYCLES` cycles. (POWDER_CYCLES is an internal parameter, set to 2).

3. **State Changes**
  - The FSM state transition must follow these rules:
     1. From _IDLE_, it can go to _HEAT_, _BEAN_SEL_, _POWDER_, _POUR_ or _IDLE_.
     2. From _BEAN_SEL_, it can go to _BEAN_SEL_, _GRIND_ or _IDLE_.
     3. From _GRIND_, it can go to _GRIND_, _HEAT_, _POWDER_ or _IDLE_.
     4. From _POWDER_, it can go to _POWDER_, _POUR_ or _IDLE_.
     5. From _HEAT_, it can go to _HEAT_, _POWDER_, _POUR_ or _IDLE_.
     6. From _POUR_, it can go to _POUR_ or _IDLE_.
  - All states can be active for more than 1 clock cycles.

4. **Error behavior**
  - When `i_sensor[3]` is asserted, `o_error` must always be asserted.
  - When the FSM state is not _IDLE_ and `i_sensor[3] == 0`, `o_error` can never be 1.

## **Expected Behavior**  
If any of the assertions fail, they should generate an **error message** indicating incorrect operation sequencing or violations of expected conditions.  

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
