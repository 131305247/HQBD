The given design consists of three modules:
- **top_manchester:** A container module that instantiates two submodules.
- **manchester_encoder:** Implements Manchester encoding.
- **manchester_decoder:** Implements Manchester decoding.

For this lint code review, **exclude** the instantiation details in the `top_manchester` module from consideration. Focus your review on the internal logic of the `manchester_encoder` and `manchester_decoder` modules. Specifically, address the following issues:

1. **Unused Signals:**  
   Identify and remove any signals that are declared but never used in the design.

2. **Mixing Blocking and Non-Blocking Assignments:**  
   Review each always_ff block to ensure that only non-blocking assignments are used for sequential logic. Correct any instances where blocking assignments are mixed with non-blocking assignments within the same clocked process.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
