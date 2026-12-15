The module `Bitstream` performs the conversion of an 8-bit byte stream into a bit stream, controlled by a finite state machine (FSM) with states `IDLE`, `WaitR`, and `Ready`. It manages data flow through input signals `rempty_in` and `rinc_in`, and outputs bits sequentially using the `o_bit` signal. The module uses internal registers to buffer incoming bytesand tracks the bit position to extract and transmit individual bits.

Perform a LINT code review on the `Bitstream` module, addressing all the following issues:

- Bit range assigned in reverse order
- Truncation of bits when assigning values
- Case conditions overlap in FSM
- Unused signal bits
- Width mismatch in the `case` expression
- Signal inferred as a latch

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
