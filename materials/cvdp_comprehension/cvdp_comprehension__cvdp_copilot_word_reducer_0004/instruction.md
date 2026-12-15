Identify the section in the specification document that describes the functionality of the following lines of code of the `Data_Reduction` module. Provide the answer only with all relevant sentences in the appropriate section of the specification.

Block of code:
```
            genvar data_index;
            for (data_index = 0; data_index < DATA_COUNT; data_index = data_index + 1) begin : bit_extraction
                assign extracted_bits[data_index] = data_in[(data_index * DATA_WIDTH) + bit_index];
            end
```