The `tmds_encoder` module at `/code/src/tmds_encoder.v` is designed to encode 8-bit video data (`D`) and control signals (`C1`, `C0`) into 10-bit TMDS symbols (`q_out`). The module includes logic to maintain DC balance over the serial link. However, during testing, the module exhibited the following unexpected behaviors:

1.  **Walking Ones Data Test**: The module fails to generate the correct encoded outputs when presented with a "walking ones" data sequence.
2.  **Walking Zeros Data Test**: The module fails to generate the correct encoded outputs for a "walking zeros" data sequence.
3.  **Special Data Patterns Test**: For specific regular data patterns (e.g., `0xFF`, `0x55`, `0xAA`), the module produces incorrect TMDS symbols.
4.  **Random Data Test**: When driven with a long sequence of random data, the module consistently produces incorrect output values.


### **Test Case Details**

#### **1. Walking Ones Data Test**

| Clock Cycle | `D` (Input) | `DE` | `C1 C0` | Expected `q_out` | Actual `q_out` |
|:-----------:|:-----------:|:----:|:-------:|:----------------:|:--------------:|
| 1           | `0x01`      | 1    | `00`    | `0b00000000`     | `0b1101010100` |
| 2           | `0x02`      | 1    | `00`    | `0b00000010`     | `0b1100000001` |
| 3           | `0x04`      | 1    | `00`    | `0b00000111`     | `0b1100000010` |
| 4           | `0x08`      | 1    | `00`    | `0b00001101`     | `0b1100000100` |
| 5           | `0x10`      | 1    | `00`    | `0b00011001`     | `0b1100001000` |
| 6           | `0x20`      | 1    | `00`    | `0b00110001`     | `0b1100010000` |
| 7           | `0x40`      | 1    | `00`    | `0b01100001`     | `0b1100100000` |
| 8           | `0x80`      | 1    | `00`    | `0b11000001`     | `0b1101000000` |
| 9           | `0x01`      | 1    | `00`    | `0b10000001`     | `0b1110000000` |
| 10          | `0x03`      | 1    | `00`    | `0b00000010`     | `0b1100000001` |

---

#### **2. Walking Zeros Data Test**

| Clock Cycle | `D` (Input) | `DE` | `C1 C0` | Expected `q_out` | Actual `q_out` |
| :---------: | :---------: | :--: | :-----: | :--------------: | :------------: |
|      1      |    `0xFE`   |   1  |   `00`  |   `0b00000000`   | `0b1101010100` |
|      2      |    `0xFD`   |   1  |   `00`  |   `0b00000000`   | `0b1111111111` |
|      3      |    `0xFB`   |   1  |   `00`  |   `0b11111101`   | `0b0000000001` |
|      4      |    `0xF7`   |   1  |   `00`  |   `0b11111011`   | `0b0000000011` |
|      5      |    `0xEF`   |   1  |   `00`  |   `0b11110111`   | `0b0000000111` |
|      6      |    `0xDF`   |   1  |   `00`  |   `0b11101110`   | `0b0011110000` |
|      7      |    `0xBF`   |   1  |   `00`  |   `0b11011111`   | `0b1011100000` |
|      8      |    `0x7F`   |   1  |   `00`  |   `0b10111111`   | `0b1011000000` |
|      9      |    `0xFE`   |   1  |   `00`  |   `0b01111111`   | `0b1010000000` |
|      10     |    `0xFC`   |   1  |   `00`  |   `0b11111110`   | `0b1011111111` |

#### **3. Special Data Patterns Test**

| Clock Cycle | `D` (Input) | `DE` | `C1 C0` | Expected `q_out` | Actual `q_out` |
| :---------: | :---------: | :--: | :-----: | :--------------: | :------------: |
|      1      |    `0x00`   |   1  |   `00`  |   `0b00000000`   | `0b1101010100` |
|      2      |    `0xFF`   |   1  |   `00`  |   `0b00000001`   | `0b1100000000` |
|      3      |    `0x55`   |   1  |   `00`  |   `0b00000001`   | `0b1100000000` |
|      4      |    `0xAA`   |   1  |   `00`  |   `0b11111110`   | `0b1101010101` |
|      5      |    `0x33`   |   1  |   `00`  |   `0b01010100`   | `0b1100110011` |
|      6      |    `0xCC`   |   1  |   `00`  |   `0b01010100`   | `0b1100110011` |
|      7      |    `0x0F`   |   1  |   `00`  |   `0b11001100`   | `0b0011101110` |
|      8      |    `0xF0`   |   1  |   `00`  |   `0b11101111`   | `0b0000001111` |
|      9      |    `0x7F`   |   1  |   `00`  |   `0b11110000`   | `0b0011111010` |
|      10     |    `0x80`   |   1  |   `00`  |   `0b01111111`   | `0b0001111111` |

#### **4. Random Data Test**

| Clock Cycle | `D` (Input) | `DE` | `C1 C0` | Expected `q_out` | Actual `q_out` |
| :---------: | :---------: | :--: | :-----: | :--------------: | :------------: |
|      1      |    `0x62`   |   1  |   `00`  |   `0b00000000`   | `0b1101010100` |
|      2      |    `0xC2`   |   1  |   `00`  |   `0b10100111`   | `0b1101100010` |
|      3      |    `0x7F`   |   1  |   `00`  |   `0b11000111`   | `0b1111000010` |
|      4      |    `0x8A`   |   1  |   `00`  |   `0b10000001`   | `0b1110000000` |
|      5      |    `0xC3`   |   1  |   `00`  |   `0b10011110`   | `0b1101110101` |
|      6      |    `0xE1`   |   1  |   `00`  |   `0b11000100`   | `0b1111000011` |
|      7      |    `0x6F`   |   1  |   `00`  |   `0b11100010`   | `0b1111100001` |
|      8      |    `0x5A`   |   1  |   `00`  |   `0b01101111`   | `0b0010001111` |
|      9      |    `0xB2`   |   1  |   `00`  |   `0b01011011`   | `0b0001100011` |
|      10     |    `0x5D`   |   1  |   `00`  |   `0b10110010`   | `0b1000111011` |

## Task:

1.  Locate the buggy RTL at `/code/src/tmds_encoder.v`.
2.  Fix the logic to resolve the behavioral errors highlighted in the test cases.
3.  Place the corrected `tmds_encoder.v` in `/code/src/`.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
