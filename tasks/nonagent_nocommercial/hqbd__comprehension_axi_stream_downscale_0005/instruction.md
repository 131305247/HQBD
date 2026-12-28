From the given `axis_resize.sv` module, identify the RTL code blocks that implement the following:

**Split the larger slave data into multiple master transactions**

A single slave transaction is divided into multiple transactions for the master to complete the operation. This is achieved using a counter and a shift operation. The counter is used to generate a valid signal for the master when the count is not equal to zero, and the shift operation is used to transmit the most significant `MASTER_DATA_WIDTH `bits(equal to the width of the master bus) first, followed by the next least significant `MASTER_DATA_WIDTH `bits.