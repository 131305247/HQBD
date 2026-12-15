Develop a **SystemVerilog testbench** for the `tensor_compute_unit` module to validate its functionality in performing matrix multiplication and other tensor operations according to specified parameters.

The tensor compute unit can perform tensor instructions such as matrix multiplication, elementwise operations, and tensor-scalar addition on two unsigned input arrays (in this context: tensors). The module must implement all tensor instructions based on the systolic array concept. A systolic array is a hardware architecture with interconnected processing elements (PEs) that synchronously compute and pass data to other PEs in a pipeline-like manner, ideal for tensor operations. Input tensors must be of dimension 2 and are stored and accessed as flat arrays. Both the dimensions of these input tensors are expected to be of the same size. Input to the tensor compute unit are the two tensors (`input_tensor1`, `input_tensor2`), scalar value (`scalar`), and instruction type (`op_type`). The module is driven by a clock(`clk`), has an asynchronous active high reset mechanism(`reset`) to reset all outputs to zero, and provides active high control signals (1 clock cycle in duration) to indicate when sorting should start (`enable`) and when it is completed (`done`). Any change in the inputs (`input_tensor1`and `input_tensor2`) in the middle of the operation must not be considered and the earlier value of the inputs must be retained. 

#### Parameterization:

- SIZE: The total number of elements along one dimension of a square matrix, where the number of rows equals the number of columns.
- INPUT_DATA_WIDTH: Bit-width of input tensor elements.
- OUTPUT_DATA_WIDTH: Derived parameter for output data width, to accommodate output without overflow

#### op_type [1:0]: Specifies the operation type:

- 00: Matrix multiplication.
- 01: Element-wise addition.
- 10: Element-wise multiplication.
- 11: Scalar addition on both input tensors

The output (`output_tensor`) is an unsigned tensor computed as a flat array. The total clock cycle for a single operation to be computed successfully is SIZE + 4. The 4 additional clock cycles in the expected latency (SIZE + 4) are split as follows: After the `start` is set to 1, it takes 1 clock cycle to move to the `IN_OPERATION` state. In the `IN_OPERATION` state, 1 additional clock cycle is required to store the inputs in a proper format in the systolic array. The remaining 2 additional clock cycles contribute to the different operations requiring different ways of collecting the result from the PE array and thus require intermediate storage of those results. 

The design consists of 3 modules:
1. Top module: tensor_compute_unit: Instantiates the pe_array based on the input and output 
2. systolic_array: This is the main module that instantiates the PEs to create an array-like structure. It implements an FSM to schedule and access the input, assigning it to the PE array, and accordingly collecting and assigning the output based on the op_type
3. processing_element: This is the basic unit responsible for performing scalar computation of the input tensor value based on the op_type. 

### Instructions to complete the given code:
Complete the logic for the processing element instantiation, processing_element module, and the insertion of inputs to the PE array as well as the logic to store intermediate and final results during the IN_OPERATION state. Define all the required signals necessary to complete the logic for the above-mentioned implementation. 

- **Complete the processing element instantiation**
  The systolic array is structured as a grid of size (SIZE x SIZE) where each element in that array is a PE. Each PE receives two inputs from two different tensors: one tensor is fed across the columns, and the other across the rows. All PEs in the same row of the systolic array share the same row input, while all PEs in the same column share the same column input.

- **Complete the  processing_element module**
  Each processing element takes two input values from two tensors. Depending on the op_type, the PE either adds or multiplies the inputs. The PE performs a MAC operation for matrix multiplication, starting with an accumulator value of 0, which updates with the previous value in subsequent clock cycles. 

- **Complete the IN_OPERATION FSM state**
  In the IN_OPERATION FSM state, the two input tensors are inserted into the systolic array in a specific manner based on the type of operation. The implementation must divide the tensors to form row and column arrays to be then inserted as the row and column of the systolic array consisting of PE arranged in a grid of size (SIZE x SIZE). Additionally, in the same state, the output from the PE array must be assigned to the intermediate result based on the `op_type`. For matrix multiplication, the output is collected from all PEs. Only the output from the diagonal PEs is stored in the intermediate result for elementwise and scalar operations. The result from the PE elements is stored in the intermediate result in row-major format. Row-major format stores a multi-dimensional array in memory with all elements of each row placed consecutively whereas column-major stores all elements of each column placed consecutively. If the results of all elements of the input tensors are computed, then collect the intermediate results in the final output (`output_tensor`) and set the done signal to mark that the computation for given input tensors has been completed. 

### Explanation for each tensor operation

1.  The matrix multiplication operation assumes that `input_tensor1` is accessed in a row-major whereas `input_tensor2` is accessed in a column-major format. Each PE is mapped to the computation of an output element in matrix multiplication. 
For example, for 2*2 matrix, 

- **PE1 Computation**

   - _1st Clock Cycle:_ 
     ```math
          \text{PE1} = a_{00} \times b_{00}
      ```
   - _2nd Clock Cycle:_ 
     ```math
       \text{PE1} = a_{00} \times b_{00} + a_{01} \times b_{10}
      ```
   - _Final Output_: 
     ```math
       \text{output}[0] = a_{00} \times b_{00} + a_{01} \times b_{10} + a_{02} \times b_{20}
      ```

- **PE2 Computation**
   - _1st Clock Cycle:_ 
    ```math
       \text{PE2} = a_{00} \times b_{01}
    ```
   -  _2nd Clock Cycle:_  
    ```math
        \text{PE2} = a_{00} \times b_{01} + a_{01} \times b_{11}
     ```
   - _Final Output_: 
     ```math
         \text{output}[1] = a_{00} \times b_{01} + a_{01} \times b_{11} + a_{02} \times b_{21}
      ```

2. For elementwise addition and multiplication it is assumed that the `input_tensor1`, `input_tensor2` 
 are accessed as row major. The input in each PE for every clock cycle remains the same. However, the output is collected only from the diagonal PE elements. 
For example for a 2*2 matrix: 

- **All PE Computation**

  - _1st Clock Cycle:_ 
    ```math
      \text{PE1} = a_{00} \times b_{00} 
    ```
     ```math
       \text{PE2} = a_{00} \times b_{10} 
     ```
     ```math
       \text{PE3} = a_{10} \times b_{00} 
      ```
      ```math
      \text{PE4} = a_{10} \times b_{10}
       ```
      ```math
        \text{output}[0] = a_{00} \times b_{00}   (PE1)
      ```
      ```math
        \text{output}[1] = a_{10} \times b_{10}   (PE4)
       ```
   - _2nd Clock Cycle:_ 
       ```math
         \text{PE1} = a_{01} \times b_{01} 
       ```
       ```math
           \text{PE2} = a_{01} \times b_{11} 
       ```
       ```math
         \text{PE3} = a_{11} \times b_{01} 
       ```
       ```math
       \text{PE4} = a_{11} \times b_{11}
       ```
       ```math
          \text{output}[2] = a_{01} \times b_{01}   (PE1)
       ```
        ```math
        \text{output}[3] = a_{11} \times b_{11}   (PE4)
        ```

## Requirements

### 1. Testbench Components
- **Parameters**:
  - `SIZE`: Defines the dimension of the matrix (e.g., 3x3).
  - `INPUT_DATA_WIDTH`: Bit-width of each element in the input tensors.
  - `OUTPUT_DATA_WIDTH`: Bit-width of each element in the output tensor, calculated based on input width and matrix size.
  - `CLOCK_PERIOD`: Clock period corresponding to a 100 MHz clock frequency.

### 2. Signals
- `clk`: Clock signal.
- `reset`: Synchronous reset signal.
- `enable`: Control signal to start operations within the DUT.
- `input_tensor1`, `input_tensor2`: Input tensors for operations.
- `scalar`: Scalar value for operations requiring a scalar (not used in initial tests).
- `op_type`: Operation type selector (e.g., matrix multiplication).
- `output_tensor`: Resultant tensor from operations.
- `done`: Signal indicating completion of the operation.

### 3. Device Under Test (DUT)
- **Tensor Compute Unit Instantiation**:
  - Configure the module with parameters like tensor size and data widths.
  - Connect all relevant inputs and outputs between the testbench and the DUT.

### 4. Testbench Functionality
- **Clock Generation**:
  - Generate a continuous clock with a defined period.
- **Expected Output Calculation**:
  - Implement tasks to compute expected results based on matrix operations.
  
### 5. Test Procedures
- **Matrix Multiplication Test**:
  - Simulate matrix multiplication with random input tensors.
  - Validate the output tensor against expected results calculated by a reference model.

### 6. Output Verification
- **Verify Matrix Multiplication**:
  - Sequentially compare each element of the computed output tensor against the expected results.
  - Log mismatches and assert errors if the output does not match the expected values.

### 7. Simulation Control
- Sequentially execute multiple test cases, managing simulation events such as reset, enable signal assertion, and waiting for the `done` signal.
- Utilize loops and conditional checks to manage dynamic tensor data generation and result validation.

## Expected Output
The testbench should:
1. Accurately simulate tensor operations specified by `op_type`.
2. Validate each computed result against a pre-calculated expected tensor.
3. Log detailed results for each test case, highlighting any discrepancies.
4. Conclude the simulation with an overall assessment indicating the success or failure of all tests.

## Deliverables
Provide a **complete SystemVerilog testbench** that effectively tests and verifies the `tensor_compute_unit` module's functionality, ensuring its reliability in tensor computations, particularly matrix multiplication, according to the defined operational parameters.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
