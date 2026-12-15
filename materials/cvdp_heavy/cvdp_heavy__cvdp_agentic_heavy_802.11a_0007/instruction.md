The `Transmitter` module at `/code/Hardware/Transmitter/Transmitter.v` is designed to construct and transmit 802.11a WiFi frames. However, during testing, the module exhibited the following unexpected behaviors:

1.  **Full Transmission Test**: The module fails to generate the correct output bitstream during a full frame transmission.
2.  **Idle State Test**: The module produces an incorrect output value after reset while in the idle state.
3.  **Preamble Bits Test**: The module fails to transmit the correct PLCP preamble sequence.

### **Test Case Details**

#### **1. Full Transmission Test**
This test checks the bit-for-bit output of the transmitter against a known-good data frame. 


| Clock Cycle | `Input` | Expected `Output` | Actual `Output` |
|:-----------:|:-------:|:-----------------:|:---------------:|
| 1           | `0`     | `0`               | `1`             |
| 2           | `0`     | `1`               | `1`             |
| 3           | `1`     | `0`               | `1`             |
| 4           | `1`     | `0`               | `1`             |
| 5           | `0`     | `0`               | `1`             |
| 6           | `0`     | `0`               | `1`             |
| 7           | `0`     | `1`               | `1`             |
| 8           | `0`     | `1`               | `1`             |
| 9           | `1`     | `0`               | `1`             |
| 10          | `1`     | `1`               | `1`             |
| 11          | `0`     | `1`               | `1`             |
| 12          | `0`     | `0`               | `1`             |
| 13          | `0`     | `0`               | `1`             |

#### **2. Idle State Test**
This test checks the module's output after reset, before the `Start` signal is asserted.


| Clock Cycle | `Reset` | `Start` | Expected `Output` | Actual `Output` |
|:-----------:|:-------:|:-------:|:-----------------:|:---------------:|
| 1           | `1`     | `0`     | `0`               | `1`             |
| 2           | `0`     | `0`     | `0`               | `1`             |
| 3           | `0`     | `0`     | `0`               | `1`             |
| 4           | `0`     | `0`     | `0`               | `1`             |
| 5           | `0`     | `0`     | `0`               | `1`             |


#### **3. Preamble Bits Test**
This test checks the initial bits of the PLCP preamble. 

| Clock Cycle | `Input` | Expected `Output` | Actual `Output` |
|:-----------:|:-------:|:-----------------:|:---------------:|
| 1           | `0`     | `1`               | `1`             |
| 2           | `0`     | `1`               | `1`             |
| 3           | `1`     | `0`               | `1`             |
| 4           | `1`     | `0`               | `1`             |
| 5           | `0`     | `1`               | `1`             |
| 6           | `0`     | `1`               | `1`             |
| 7           | `0`     | `0`               | `1`             |
| 8           | `0`     | `0`               | `1`             |
| 9           | `1`     | `1`               | `1`             |
| 10          | `1`     | `1`               | `1`             |


## Task

1.  Locate the buggy RTL at `/code/Hardware/Transmitter/Transmitter.v`.
2.  Fix the logic to resolve the behavioral errors highlighted in the test cases.
3.  Place the corrected `Transmitter.v` file in `/code/Hardware/Transmitter/`.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
