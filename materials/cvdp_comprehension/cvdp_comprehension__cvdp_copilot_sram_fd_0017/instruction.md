From the given `cvdp_sram_fd` module, identify the block of the RTL code that ensures that read operation takes priority as described in the below section of the specification. Provide the response only in a single code block relevant to this operation.

#### The snippet of the documentation:
- **Priority**
  - If both read and write are enabled on Port A, the **Read operation takes precedence** over the write operation, where data previously stored at the address appears on the output while the input data is being stored in memory.