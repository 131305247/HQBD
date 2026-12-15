Implement a SystemVerilog test-bench named `tb` in `tb_hash_func.sv` in the `/code/hardware/tests/` directory that validates the **Hash Function** (`hash_func`) by checking it for the following bugs. Refer to the given specifications for additional details.

---

## Test-bench specification

### 1.  DUT instantiation

* Instantiate `hash_func` as **`uu_hash_func`** and connect every port.
* Generate a 100 MHz free-running clock `clk` (10 ns period).
* Assert a synchronous active-high reset `rst` for 1 cycle right after the first clock cycle, then release it.

### 2.  Stimulus plan

Create four tests to validate the module. Perform them with an appropriate number of cycles and repeat them as required.

* **Test 1 - Reset test**

  * Set all inputs except stall to zero during the reset.
  * After the reset is done, check if all the outputs are reset.

* **Test 2 - Stall test**

  * Stall the module.
  * Set all other inputs to random values.

* **Test 3 - Fixed input test**

  * Disable the stall for the module.
  * Set inputs to a random value and fix them during the test.

* **Test 4 - Changing input test**

  * Disable the stall for the module.
  * Set inputs to a random value.
  * Change the inputs at least once during the test.


### 3.  Checker logic

For all tests, check the response of the interface every clock cycle. If any of the outputs don't match the expected behavior, display `$error` and set the flag so the respective test displays a "Test failed". If no errors are encountered, display a "Test passed" for that test.

---

### Deliverable

A single file **`/code/hardware/tests/tb_hash_func.sv`** that:

* Generates all the test scenarios above.
* Instantiates the DUT.
* Implements the checker logic and the result summary exactly as specified.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
