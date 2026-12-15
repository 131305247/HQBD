The module `elevator_control_system` is an FSM-based elevator control system that manages multiple floors, prioritizes call requests, and handles emergency stops. It operates across six states: `IDLE`, `MOVING_UP`, `MOVING_DOWN`, `EMERGENCY_HALT`, `DOOR_OPEN`, and `OVERLOAD_HALT`, ensuring smooth and safe elevator operation.

Perform a LINT code review on the `elevator_control_system` module, addressing all the following issues:

- Incomplete case statement coverage  
- Blocking assignment used in a sequential process  
- Conflicting blocking and non-blocking assignments to the same variable
- Delayed assignment inside a combinational block 

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
