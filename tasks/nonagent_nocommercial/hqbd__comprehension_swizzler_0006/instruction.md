From the given swizzler RTL module, identify the block of RTL code that extracts the individual lane indices from `mapping_in` for all `N` lanes. The operation details are given below:

- *Mapping Operation*:  
  - For all `N` lanes, the non-overlapping continuous chunks of log<sub>2</sub>N bits in the input `mapping_in` are used to extract the indices for each lane, which are then stored which will be further used to map the `data_in`.

Provide the response as a single code block.