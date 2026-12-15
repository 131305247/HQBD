**The `hill_cipher` module** is designed to encrypt a 15-bit plaintext (composed of three 5-bit letters) using a 45-bit key (interpreted as a 3×3 matrix of 5-bit elements). The module operates in a finite state machine, transitioning through `IDLE`, `COMPUTE`, `COMPUTE_MOD`, and `DONE` states, and outputs a 15-bit ciphertext alongside a `done` signal.

Perform a **LINT code review** on the `hill_cipher` module, addressing the following issues:

- **Bit truncation warnings**  
- **Modulo operation width mismatches**  
- **Mismatch between declared signal widths and assigned constants**  
- **Signal initialization**  

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
