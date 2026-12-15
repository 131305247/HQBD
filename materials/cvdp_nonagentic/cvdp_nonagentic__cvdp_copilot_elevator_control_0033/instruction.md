The module `elevator_control_system` implements an FSM-based elevator control system capable of managing multiple floors, handling call requests, and responding to emergency stops. The system transitions between five states: `IDLE`, `MOVING_UP`, `MOVING_DOWN`, `EMERGENCY_HALT`, `DOOR_OPEN` and `OVERLOAD_HALT`. It prioritizes floor requests based on direction, moving to the highest or lowest requested floor accordingly. The `elevator_control_system` module instantiates the `floor_to_seven_segment` module, which should be excluded from consideration during the review

Perform a LINT code review on the `elevator_control_system` module, addressing all the following issues:

- Truncation of bits when assigning values  
- Width mismatch in assignments  
- Unused signal bits  
- Incomplete `case` statement coverage  
- Blocking assignment used in a sequential process  
- Conflicting blocked and non-blocking assignments  

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
