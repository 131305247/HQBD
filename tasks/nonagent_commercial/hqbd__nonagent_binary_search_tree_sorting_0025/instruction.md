Modify the given SystemVerilog testbench `bst_sort_tb` that contains a module `tb_bst_sorter` to validate the output for a binary search tree (BST) based sorting algorithm design `binary_search_tree_sort`. The design processes an array of unsigned integers with a parameterizable size, ARRAY_SIZE (number of elements in the array, will be greater than 0). The testbench should be for a design that sorts an input array in ascending order using the BST insertion and in-order traversal logic. The stimulus for testing the design is already provided and based on this given list of test cases, the testbench should be modified to add checkers that thoroughly test the module's capability to sort arrays of various sizes and data values correctly.

A BST is a data structure where each node has a key, and its left child contains keys less than or equal to the node, while its right child contains keys greater than the node and thereby constructs a tree. The algorithm organizes the integers into a binary search tree and traverses the tree to produce a sorted output array.

### Design Details

**Parameterization**

- **ARRAY_SIZE**: Specifies the number of elements in the input array.
  - Default: 15
- **DATA_WIDTH**: Specifies the bit-width of each array element.
  - Default: 32

**Functionality**

- **Sorting Process**: 
  The design takes an unsorted array and constructs a binary search tree (BST). It then performs an in-order traversal of the tree to produce a sorted array. The sorting process is controlled using the `start` and `done` signals.

   - For constructing a BST from an input array, each number in the array is processed one at a time. For each node comparison with the current node (the node to be traversed and checked for insertion of the new node), the algorithm decides whether to move left or right. If the chosen child pointer is NULL, it inserts the new key there, and if the child node already exists, the current node is updated to that child so the process can repeat until a NULL position is found.

  - For traversing a previously constructed binary search tree (BST) and producing a sorted array as output, stack and stack pointer (sp) are used to efficiently manage the recursive in-order traversal of the tree. The traversal begins concurrently with both the left and right subtree of the root node, continues by processing and storing the current_node, and finally merges the left and right sub-tree with the keys from the left subtree at the lower index followed by the root node and then the keys from the right subtree.
  
- **Control Signals**: 
  - **start**: An active-high signal indicating the start of the sorting operation. When asserted, the sorting begins.
  - **done**: An active-high signal that indicates the sorting operation has been completed. It is asserted after the sorting process is finished.
  
- **Array Processing**:
  The input array, **data_in**, should remain unchanged once the sorting process begins. Any changes to the input during the sorting operation should not be considered.
  
**Inputs and Outputs**

**Inputs:**

- **clk**: Clock signal for synchronization. The design is synchronized to the positive edge of this clock.
- **reset**: Active-high asynchronous reset.When asserted, it immediately resets all outputs to zero, including the **sorted_out** array and **done** signal.
- **start**: Active-high signal for 1 clock cycle to initiate the sorting process.
- **data_in [ARRAY_SIZE*DATA_WIDTH-1:0]**: The unsorted input array that will be sorted by the BST-based algorithm.

**Outputs:**

- **done**: Active-high signal for 1 clock cycle that indicates when the sorting operation is complete.
- **sorted_out [ARRAY_SIZE*DATA_WIDTH-1:0]**: The sorted array output in ascending order, such that the smallest element is at index 0 and the largest element is at index ARRAY_SIZE.

**Latency Analysis**

- After the **start** signal is asserted, one clock cycle is required to transition to the state where the construction of the BST starts.

- **Construction of BST from the given ‘data_in’**: The total latency for building the tree depends on the **ARRAY_SIZE** and involves multiple clock cycles for each insertion and comparison of nodes in the tree.

 - **In-order traversal of the constructed BST to sort the given ‘data_in’**: The latency for sorting is dependent on the depth of the tree and the traversal logic.

- **Latency Scenarios**: In all the following scenarios, an additional one clock cycle is to be considered for handling the **start** signal and transitioning to BST construction.

    - **Scenario 1: For an array with ARRAY_SIZE = 1**:
**BST construction latency**: For any node, 2 * ARRAY_SIZE is the total latency for all nodes for initialization and insertion while constructing the BST. Additionally, Initialization and completion take an additional 2 clock cycles.  For a single node, ARRAY_SIZE=1, so BST construction latency is equal to 4.
**In-order BST traversal and sorting latency**: The sorting operation for one node will involve initialization, processing the node, identifying that traversal is complete, and setting the **done** signal. This results in a latency of 4 clock cycles
 
       Total Latency =  1 + 4 + 4 

    - **Scenario 2: For a reverse-sorted array**:
**BST construction latency**: The total latency involves inserting each node and traversing the tree to find the correct insertion position. For each node except the root, the depth of the node increases with each insertion. The total latency can be calculated as ((ARRAY_SIZE - 1) * ARRAY_SIZE)/2 + 2 * ARRAY_SIZE + 2 clock cycles for the BST construction.
**In-order BST traversal and sorting latency**: In the case of reverse sorted arrays, only the left subtree is traversed, with each node in the left subtree taking 2 clock cycles: one for checking the node and one for checking its right child. The latency is then calculated as 4 + 2 * (ARRAY_SIZE - 1) where the additional four clock cycles are similar to the one in Scenario 1 for ARRAY_SIZE = 1.

       Total Latency = 1 + (((ARRAY_SIZE - 1) * ARRAY_SIZE)/2 + 2 * ARRAY_SIZE + 2) + 2 * (ARRAY_SIZE - 1) + 4

   - **Scenario 3: For a sorted array (ascending order)**:
**BST construction latency**: The tree will still be built node-by-node, with each node being inserted at a depth determined by the current state of the tree. The total latency follows the same formula as for a reverse-sorted array, so the latency depends on the depth of the insertion.
**In-order BST traversal and sorting latency**: In the case of sorted arrays, only the right subtree is traversed, with each node in the right subtree taking 2 clock cycles: one for checking the node and one for checking its left child. The latency is then calculated as 4 + 2 * (ARRAY_SIZE - 1) clock cycles for the in-order traversal of constructed BST similar to the reverse sorted array. Since the latency for constructing the tree and in-order traversal is similar for both sorted and reverse-sorted scenarios, then their total latency is also the same. 

### Testbench Requirements:

**Instantiation**

- **Module Instance**: The BST-based sorting module `binary_search_tree_sort` is already instantiated as `dut`, with all input and output signals connected for testing.

**Device Under Test (DUT)**

- BST-based sorting module `binary_search_tree_sort` has been configured with the parameters for `ARRAY_SIZE` and `DATA_WIDTH`.
- DUT is connected to the testbench signals for clock, reset, control, and data handling.

**Existing Input Generation**

- **Array Generation**: The testbench generates multiple test cases with different values for **data_in**, including edge cases such as an array with the same elements, an already sorted array, and a reverse-sorted array.
- **Clock Generation**: Generate a continuous clock with a period of 10 ns (100 MHz frequency).

**Validation**
- **Sorting Reference Model**: Modify the testbench to implement reference sorting of an array using a standard sorting algorithm that repeatedly scans the array, comparing each element with all subsequent elements and swapping them if they are out of order to arrange the numbers in ascending order and generate expected results for verification.

**Control Signal Handling**:

- The **start** signal has already been asserted to trigger the sorting process. The testbench must wait until the **done** signal is asserted ( to wait for the sorting to be completed) to validate the actual output against the expected one. 
- The new input **data_in** along with the start signal is asserted after the **done**  signal for the previous input array is asserted to high. This process is repeated to cover different sequences of input_data. 
- Testbench must validate the output and the latency once the **done** signal is asserted signaling that the sorting is completed.
- The testbench should validate that the **sorted_out** array matches the expected sorted order of **data_in**.

**Latency Validation**:

- The testbench should verify the latency by counting the clock cycle right after the **start** signal is set and stop the count when the **done** signal is asserted. The number of clock cycles between the **start** and **done** signal is checked against the expected latency. Due to the complex nature of the `binary_search_tree_sort` design,  it is difficult to calculate latency for different input scenarios. The testbench must, therefore, restrict the expected latency calculation to only worst-case scenarios (arrays sorted in ascending and descending order). The expected latency must be calculated as a sum for both **BST construction** and **In-order traversal and sorting** and the additional one clock cycle after the **start** is asserted.

## Simulation Control
- Execute the test cases using procedural blocks, monitoring the process with appropriate delays and synchronization methods.
- Use `$display` for logging results and `$error` for mismatches to facilitate debugging.

## Test Procedure

1. Initialization and Reset: Apply an initial reset to the DUT before starting the test sequence.
2. Provide the given set of test cases as inputs to the design.
  - Different sets of test cases include random values and worst-case scenarios such as input as a sorted array, reverse sorted array, and and duplicates.
3. Execute the reference sorting implementation on the provided input array.
4. The sorted output **sorted_out** must be checked for all of its indices against the calculated expected output from the reference sorting implementation after the **done** signal is asserted
4. Validate the latency calculated against the expected latency only for the worst-case scenarios. 

## Deliverables
Modified the testbench that uses the provided tests and verifies the `binary_search_tree_sort` module's functionality to ensure it correctly sorts the given input array provided in the testcases.  

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
