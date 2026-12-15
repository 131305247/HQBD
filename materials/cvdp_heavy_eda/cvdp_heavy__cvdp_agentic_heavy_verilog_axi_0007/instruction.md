Implement a SystemVerilog test-bench named `tb` in `tb_axil_ram.sv`** in the `/code/tb/` directory that validates the **AXI4-Lite RAM** (`axil_ram`) by checking it for the following bugs. Refer to the given specifications for additional details.

---

## Test-bench specification

### 1.  DUT instantiation

* Instantiate `axil_ram` as **`uu_axil_ram`** and connect every port.
* Generate a 50 MHz free-running clock `clk` (20 ns period).
* Assert a synchronous active-high reset `rst` for 1 cycle right after the first clock cycle, then release it.

### 2.  Stimulus plan

Create four tests to validate the module.

* **Test 1 - Reset test**

  * Set all inputs to zero during the reset.
  * After the reset is done, check if all the outputs are reset.

* **Test 2 - Read/Write test**

  * Write in a random register a random value.
  * Then read that same register.

* **Test 3 - Multiple Read/Write test**

  * Write in a random unique address a random value.
  * Then read that same register.
  * Repeat this multiple times.

* **Test 4 - Strobe overwrite test**

  * Write in the same address multiple times with different strobes.
  * Validate what was written.


### 3.  Checker logic

For all tests, check every clock cycle the response of the interface. If any of the outputs don't match the expected behavior, display `$error` and set the flag so the respective test displays a "Test failed". If no errors are encountered, display a "Test passed" for that test.


### 4.  End-of-test summary

After all scenarios have run:

* If **any** flag is set:

  * List every violation that occurred and print a failure
  * Otherwise print that tests have passed

---

### Deliverable

A single file **`/code/tb/tb_axil_ram.sv`** that:

* Generates all the test scenarios above.
* Instantiates the DUT.
* Implements the checker logic and the result summary exactly as specified.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
