A submodule verification was executed using a testbench located in `/code/tb/`, targeting the RTL implementation of the module under test `axil_ram`.

The module is a simple register bank module that has an AXI4-Lite slave interface to read and write data. It should follow the specification to store the data to be written in the correct address when the master performs a **Write** transaction, and read from the correct address when the master performs a **Read** transaction.

The current RTL is failing in all tests performed in the testbench. Fix the required RTL files without changing the testbench files, ensuring that the tests that validate the `axil_ram` module do not raise errors and ensuring that it follows the given specifications. You can remove/add or rename any internal signals as required to make the corrections.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
