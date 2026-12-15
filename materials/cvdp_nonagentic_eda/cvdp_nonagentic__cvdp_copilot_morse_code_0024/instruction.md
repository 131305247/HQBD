Modify the SystemVerilog testbench `tb_morse_encoder` to add the functionality of checker to test the `morse_encoder` module. The testbench provided in the context already has stimulus generator for many test cases. The purpose of the testbench checker is to verify the functionality of the Morse Encoder against the given design specification.

---

### Design Specification:

A Morse encoder is a digital circuit that converts ASCII characters (A, 0-9) into their corresponding Morse code representation. The Morse encoder module outputs a 6-bit Morse code and its associated length. If the input character is not supported (invalid input), the encoder should output `morse_out` = 6'b000000 and `morse_length` = 4'b0000. The design follows combinational logic.

---
#### Morse Code Mappings:

| ASCII Input | Character | Morse Code | Morse Output (6 bits) | Length |
|-------------|-----------|------------|-----------------------|--------|
| 8'h41       | A         | .-         | 6'b01                 | 2      |
| 8'h42       | B         | -...       | 6'b1000               | 4      |
| 8'h43       | C         | -.-.       | 6'b1010               | 4      |
| 8'h44       | D         | -..        | 6'b100                | 3      |
| 8'h45       | E         | .          | 6'b1                  | 1      |
| 8'h46       | F         | ..-.       | 6'b0010               | 4      |
| 8'h47       | G         | --.        | 6'b110                | 3      |
| 8'h48       | H         | ....       | 6'b0000               | 4      |
| 8'h49       | I         | ..         | 6'b00                 | 2      |
| 8'h4A       | J         | .---       | 6'b0111               | 4      |
| 8'h4B       | K         | -.-        | 6'b101                | 3      |
| 8'h4C       | L         | .-..       | 6'b0100               | 4      |
| 8'h4D       | M         | --         | 6'b11                 | 2      |
| 8'h4E       | N         | -.         | 6'b10                 | 2      |
| 8'h4F       | O         | ---        | 6'b111                | 3      |
| 8'h50       | P         | .--.       | 6'b0110               | 4      |
| 8'h51       | Q         | --.-       | 6'b1101               | 4      |
| 8'h52       | R         | .-.        | 6'b010                | 3      |
| 8'h53       | S         | ...        | 6'b000                | 3      |
| 8'h54       | T         | -          | 6'b1                  | 1      |
| 8'h55       | U         | ..-        | 6'b001                | 3      |
| 8'h56       | V         | ...-       | 6'b0001               | 4      |
| 8'h57       | W         | .--        | 6'b011                | 3      |
| 8'h58       | X         | -..-       | 6'b1001               | 4      |
| 8'h59       | Y         | -.--       | 6'b1011               | 4      |
| 8'h5A       | Z         | --..       | 6'b1100               | 4      |
| 8'h30       | 0         | -----      | 6'b11111              | 5      |
| 8'h31       | 1         | .----      | 6'b01111              | 5      |
| 8'h32       | 2         | ..---      | 6'b00111              | 5      |
| 8'h33       | 3         | ...--      | 6'b00011              | 5      |
| 8'h34       | 4         | ....-      | 6'b00001              | 5      |
| 8'h35       | 5         | .....      | 6'b00000              | 5      |
| 8'h36       | 6         | -....      | 6'b10000              | 5      |
| 8'h37       | 7         | --...      | 6'b11000              | 5      |
| 8'h38       | 8         | ---..      | 6'b11100              | 5      |
| 8'h39       | 9         | ----.      | 6'b11110              | 5      |
---

####  Edge Cases:

Invalid inputs should produce `morse_out` = 6'b000000 and `morse_length` = 4'b0000.

---

### Example Operations:

#### Example 1: Encoding a Valid Input

- Input:` ascii_in` = 8'h41 (A)
- Expected Output: `morse_out` = 6'b01,` morse_length `= 2
- Example 2: Encoding an Invalid Input
- Input: `ascii_in` = 8'h20 (Space, invalid character)
- Expected Output: `morse_out` = 6'b000000, `morse_length` = 4'b0000

---

### Checker Requirements

- Implement a function to calculate the expected values of `morse_out` and `morse_length` for a given ASCII input (`ascii_in`).
- Compare the module outputs (`morse_out` and `morse_length`) with the calculated expected values.
- Log errors if the outputs do not match the expected values.
- Print success messages for passing test cases.
- Ensure that the checker operates on all the stimulus generated test cases


#### Deliverables

- Provide a modified Verilog testbench implementation that meets the above requirements and verifies the functionality of the `morse_encoder` module.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
