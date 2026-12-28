The current `dig_stopwatch` module functions as a count-up stopwatch, initializing to a default state of 00:00:00 upon reset. The stopwatch increments seconds, minutes, and hours sequentially when the `start_stop` signal is asserted high. The module stops incrementing when the `start_stop` signal is deasserted.

### Modification Requirements
Modify the digital stopwatch SystemVerilog RTL to function as a countdown timer, ensuring it meets the following requirements to accurately count down from a specified, loaded time value. The module must support the ability to load a custom time and decrement the timer sequentially. The module must still be named `dig_stopwatch` but should only support count-down functionality.

Retain the current interface of the design and include 4 new input signals:
- `load`: Asynchronous active-high signal, when asserted, the timer should immediately load the specified values from `load_hours`, `load_minutes`, and `load_seconds`.                   
- `[4:0] load_hours`: Input signal representing the number of hours to load. Valid range: 0 to 23 (inclusive).       
- `[5:0] load_minutes`: Input signal representing the number of minutes to load. Valid range: 0 to 59 (inclusive)     
- `[5:0] load_seconds`: Input signal representing the number of seconds to load. Valid range: 0 to 59 (inclusive).  

## 1. Initialization and Reset Behavior
- The `reset` signal, when high, should immediately reinitialize the timer to **00:00:00**, overriding any current state, regardless of whether `start_stop` or `load` is asserted.

## 2. Load and Countdown Behavior
-  The inputs `load_hours`, `load_minutes`, and `load_seconds` are provided to initialize or load the timer with specific start values. These inputs allow the timer to be set to desired values. 
- Countdown occurs synchronous to the positive edge of the input clock only when `start_stop` is asserted and load is deasserted. 
- When the `load` signal is asserted, the timer should load the preset values for hours, minutes, and seconds in the same clock cycle.
- These values must adhere to their respective ranges.
- If any input exceeds its range, it should default to the maximum valid value. 
  - Example: Loading 25 hours should result in 23 hours, 60 minutes should result in 59 minutes, and 60 seconds should result in 59 seconds.
- If `load` is asserted while the timer is counting down (with `start_stop` asserted), the timer allows the loading of new values and should start counting down from new loaded values at the next clock cycle if `load` is deasserted.

## 3. Pause and Resume Behavior
- If `start_stop` is deasserted mid-countdown, the timer must hold its current values for hours, minutes, and seconds without decrementing further. Additionally, the internal clock divider (counter) used for generating the one-second pulse must pause, retaining any progress toward completing the current one-second interval.
- When `start_stop` is reasserted, the countdown should resume seamlessly from the paused state.

## 4. Stopping at Zero
- The countdown must stop at **00:00:00** and hold this state until either:
  - The timer is reset or
  - New values are loaded using the `load` signal.
- After a full countdown to 00:00:00, if a new value is loaded while `start_stop` is high and `load` is subsequently deasserted without a reset, the timer is expected to count down from the loaded value.

## 5. Edge Cases and Special Handling

### Underflow Conditions
- The timer must handle underflow conditions smoothly. For example:
  - When decrementing from **0 hours, 0 minutes, 1 second** (0:00:01), it should transition to **0:00:00** and stop without further decrementing.

## 6. Correct Transition Handling
- The timer must decrement values accurately, ensuring smooth transitions between time units:
  - From **0:01:00** to **0:00:59**.
  - From **1:00:00** to **0:59:59**.
  - From **0:00:01** to **0:00:00**.


## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
