Modify the RTL code for the Elevator Control System to include an additional feature for a seven-segment display (`seven_seg_out`). The purpose of this feature is to visually represent the current floor on a 7-segment display, allowing passengers or external systems to easily identify the elevator's position.

### Support for Seven-Segment Display:
- Introduce a new output signal, `seven_seg_out`, to the design. This signal will represent the seven segments (`a-g`) of the display, where a is represented by MSB and g is represented by LSB.
`seven_seg_out`[6:0]
- The `seven_seg_out` signal should dynamically update based on the `current_floor` signal, which holds the elevator's present floor.
- Use a combinational block to map the `current_floor` binary value to its corresponding 7-segment representation (0-9). For invalid floors, the display should remain blank (`seven_seg_out = 7'b0000000`).

### **Implementation Requirements:**
- Add the seven-segment conversion logic as a new module (`floor_to_seven_segment`).
- The seven-segment display supports only single-digit floors (0-9), restricting the total number of floors (N) to a maximum of 9.

a-g corresponds to the segments of the display:
 ```
 --a--
|     |
f     b
 --g--
|     |
e     c
 --d--


```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
