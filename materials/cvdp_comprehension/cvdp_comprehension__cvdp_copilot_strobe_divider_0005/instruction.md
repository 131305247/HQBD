The test plan for the **strobe_divider** module specifies the following test case:  

| **Test Case ID** | **Description**                                       | **Latency_g** | **Expected Result**                              |  
|-------------------|-------------------------------------------------------|---------------|-------------------------------------------------|  
| **TC_04**         | `Out_Ready` deassertion (backpressure).              | Both          | `Out_Valid` held high until `Out_Ready = 1`.   |  

Locate the corresponding testbench code that validates the `strobe_divider` module’s behavior under backpressure when the `Out_Ready` signal is de-asserted. Provide the relevant testbench snippets.