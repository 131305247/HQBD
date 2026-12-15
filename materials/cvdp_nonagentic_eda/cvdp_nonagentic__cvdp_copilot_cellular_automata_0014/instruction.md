Can you add an immediate assertion in the RTL design of the Cellular Automata (`pseudoRandGenerator_ca`) module to check whether the `CA_seed` is initialized to all zeros (16'd0)? Add a suitable SystemVerilog assertion statement in the RTL code that displays an error message when the Cellular Automata is loaded with an all-zero seed. The assertion should check that `CA_seed` is not equal to zero during reset, as initializing the Cellular Automata with an all-zero seed will cause the `CA_out` to remain at zero indefinitely, which is invalid for generating pseudorandom outputs.

The assertion should be added to ensure the `CA_seed` is a non-zero value before the module begins operating. If the `CA_seed` is zero, the assertion should trigger an error message and display an error message during the simulation.

## Interface:
### **Inputs**:
- `clock (1-bit)`: The positive edged clock signal driving the module.
- `reset (1-bit)`: The active-high synchronous reset signal, which resets the Cellular Automata to the `CA_seed`.
- `CA_seed (16-bit,[15:0])`: A 16-bit input seed used for initialization and subsequent operations of the Cellular Automata.
### **Outputs**:
- `CA_out (16-bit,[15:0])`: The 16-bit output representing the current state of the Cellular Automata.


## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
