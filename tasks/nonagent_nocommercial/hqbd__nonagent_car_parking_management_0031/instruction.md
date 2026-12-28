The module `car_parking_system` is an FSM-based parking management system that tracks vehicle entries, exits, parking fees, and warning alerts. It dynamically adjusts fees based on time-of-day constraints and supports alerts for overstayed vehicles. The system operates in four states: `IDLE`, `ENTRY_PROCESSING`, `EXIT_PROCESSING`, and `FULL`, managing vehicle movement and parking availability.

Perform a LINT code review on the `car_parking_system` module, addressing all the following issues:

- Unused signal declarations  
- Non-blocking assignments in combinational processes  
- Incorrect delay handling in simulation timing  


## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
