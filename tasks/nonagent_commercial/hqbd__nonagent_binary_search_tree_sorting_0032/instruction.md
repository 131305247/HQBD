Modify the System Verilog testbench named `binary_search_tree_search_node_tb` to implement a checker that validates output for a `search_binary_search_tree` module that performs a search for a given key in a binary search tree (BST). The stimulus is already provided and the task is to implement checker logic to validate the correctness of the output of the given stimulus.

## Design Specification:

The BST is a structure formed where each node contains a key, with its `left_child` containing `keys` less than or equal to the node, and its `right_child` containing `keys` greater than the node. The module should locate the position of the `search_key` in the array sorted with the constructed BST. The position where the `search_key` is located is based on its **position in the sorted array** (sorted such that the smallest element is at index 0 and the largest element is at index `ARRAY_SIZE`-1). For duplicate keys, the position of the duplicated key present at the lowest index of the sorted array is returned. The array is not sorted in this module. However, the BST is constructed in a way that traversing to the nodes results in a sorted array. The module doesn't wait for the complete BST to be traversed. As soon as the `search_key` is found and its position is located, the module stops its search and transitions to the final state. 

**Parameterization**

- **ARRAY_SIZE**: Specifies the number of elements in the input array.
  - Default: 15
- **DATA_WIDTH**: Specifies the bit-width of each array element.
  - Default: 16

### Inputs:
- `[ARRAY_SIZE*DATA_WIDTH-1:0] keys`: A packed array containing the node values of the BST.
- `[ARRAY_SIZE*($clog2(ARRAY_SIZE)+1)-1:0] left_child`: A packed array containing the left child pointers for each node in the BST.
- `[ARRAY_SIZE*($clog2(ARRAY_SIZE)+1)-1:0] right_child`: A packed array containing the right child pointers for each node in the BST.
- `[$clog2(ARRAY_SIZE):0] root`: The index of the root node (always 0 except for an empty BST, assuming the BST is constructed such that the first element in the arrays corresponds to the root node). For an empty BST, `root` is assigned an invalid index where all bits are set to 1; Eg: 15 (for ARRAY_SIZE = 7) 
- `[DATA_WIDTH-1:0] search_key`: The key to search for in the BST.
- `start`: 1-Bit active high signal to initiate the search (1 clock cycle in duration).
- `clk`: Clock signal. The design is synchronized to the positive edge of this clock.
- `reset`: Asynchronous active high reset to reset all control signal outputs to zero and `key_position` to null pointer (all 1s).

### Outputs
- `[$clog2(ARRAY_SIZE):0] key_position`: The position of the `search_key` in the BST with respect to its sorted position. Updated at the same time when the `complete_found` is asserted. If the `search_key` is not found in the constructed BST or if the tree is empty (indicated by all entries in `left_child`, `right_child` being null pointers, and all `keys` being zero) the module sets all the bits of `key_position` to 1 (null position). Value is held stable until the next search starts and is reset to the null pointer when `start` is asserted until the new search operation is complete.
- `complete_found`: 1-Bit active high signal that is asserted once the search is complete, indicating that the key was found (1 clock cycle in duration). If the `search_key` is not found in the constructed BST or if the tree is empty `complete_found` remains at 0.
- `search_invalid`: 1-Bit active high signal that is asserted when the BST is empty or when the `search_key` doesn't exist in the given BST (1 clock cycle in duration). 

**FSM (Finite State Machine) Design**:
The search process is controlled by an FSM with the following states:

1. **S_IDLE**: The system resets intermediate variables and the outputs (`complete_found`, `key_position`, `search_invalid`) and waits for the `start` signal. 
2. **S_INIT**: The search begins by comparing the `search_key` with the root node and decides the direction of traversal (left or right). The FSM progresses correctly based on the comparison of the `search_key` with the `root` node in the BST, updating the traversal direction accordingly or stopping if there exists no left sub-tree and if the key at `root` = `search_key`.
3. **S_SEARCH_LEFT**: The FSM traverses the left subtree if the `search_key` is less than the `root` node.
4. **S_SEARCH_LEFT_RIGHT**: The FSM traverses both left and right subtrees if the `search_key` is greater than the `root` node.
5. **S_COMPLETE_SEARCH**: The FSM outputs the signals `complete_found`, `key_position`, and  `search_invalid`. Thus, asserts the correct output based on whether the `search_key` is found. 

**Search Process**:
- If the `search_key` is less than the current node’s key, the FSM moves to the left child (**S_SEARCH_LEFT**).
- If the `search_key` is greater than the current node’s key, the FSM moves to the right child (**S_SEARCH_LEFT_RIGHT**).
- If the `search_key` equals the `root` node’s key, the search is complete. However to find the `key_position`, it is required to traverse through the left sub-tree if it exists. 
- If while traversing the left sub-tree, the `search_key` is found, the traversing is stopped and the `key_position` is updated. However, for the right sub-tree, traversing for both the left sub-tree needs to be completed as the position of the left sub-tree is required to find the position of the key found in the right sub-tree.
- If the `search_key` is not found within the expected latency (i.e., the search does not complete after traversing the entire tree), the `complete_found` signal should not be asserted, indicating the key is not present, and `search_invalid` should be set to 1. 
- When the tree is empty (all zero `keys` and all 1s in `left_child` and `right_child`), the module should detect that the tree has no valid root and not proceed with traversal. `search_invalid` should be set to 1 in 3 clock cycles from the assertion of `start`.

**Latency Analysis**:
- The latency for the search depends on the depth of the tree. In the worst case, the FSM will traverse the depth of the tree. Additionally, it takes 2 clock cycles in the **S_INIT** and **S_COMPLETE_SEARCH** states.

- Example 1 (Right-skewed tree):
    -  **Largest node**: The worst case scenario is for searching the largest node in the right-skewed tree (BST with no left sub-tree and all the elements are present in the right sub-tree. Each node only has a right child). The design traverses the entire depth of the tree (`ARRAY_SIZE`) until a child of a node does not exist (until the largest key is reached) and re-traverses the depth of the tree again until the key of the node matches the `search_key` to update the `key_position`. This leads to a latency of `ARRAY_SIZE` * 2 number of clock cycles. Additionally, it takes 2 clock cycles in the **S_INIT** and **S_COMPLETE_SEARCH** states. So total latency is `ARRAY_SIZE` * 2 + 2.
    -  **Smallest node**: Searching for the smallest node in the right-skewed tree is a simple scenario as the smallest node is the root node and it takes 3 clock cycles to move to the **S_INIT**, check if the `search_key`= root and move to the **S_COMPLETE_SEARCH** state to set the control signals. 

- Example 2 (Left-skewed tree): 
    - **Largest node**: The largest node in the left-skewed tree (a tree where each node only has a left child) is the root node. The total latency in searching for the largest nodes involves traversing up to the depth and retraversing back to the root node which takes `ARRAY_SIZE` * 2 clock cycles. Additionally, it takes 2 clock cycles in the **S_INIT** and **S_COMPLETE_SEARCH** states. So total latency is `ARRAY_SIZE` * 2 + 2.
    - **Smallest node**: If the `search_key` matches the smallest node in the left skewed tree (BST with no right sub-tree and all the elements are present in the left sub-tree). The latency for all keys to be traversed once until the depth of the left sub-tree (until the smallest key) is equal to `ARRAY_SIZE`. The process is then stopped and the `key_position` is updated for the smallest key which takes 1 more clock cycle. Similar to other cases, it takes 2 clock cycles in the **S_INIT** and **S_COMPLETE_SEARCH** states. So total latency is `ARRAY_SIZE` + 1 + 2.

- Example 3 (Empty tree or tree with only root node present):
    -  An empty tree or a tree with only a root node present takes approx 3 clock cycles to move to the **S_INIT**, check if the `search_key` is equal to the key of the root or if the tree is empty, and move to the **S_COMPLETE_SEARCH** state to set the control signals. 

## Testbench Requirements:

### Instantiation

- **Module Instance**: The module `search_binary_search_tree` is already instantiated as `dut` in the given testbench, with all input and output signals connected for testing.

### Existing Input Generation

- **BST Generation**: 
  - The testbench already contains stimulus that generates multiple BSTs with random `keys`, `left_child`, and `right_child`, ensuring a valid BST structure.  
  - It covers various cases, including:  
     - All values equal  
     - Sorted arrays (ascending/descending)  
     - An empty tree where `root`, `left_child`, and `right_child` are set to one, and `keys` are zero  

- **Search Key (`search_key`) Generation**: 
  - The testbench also has logic for random selection of `search_key` from the BST’s `keys`, including worst-case scenarios (smallest/largest values).  
  - An invalid `search_key` is generated to test scenarios where the value is absent from the BST.  

- **Control Signal Handling**:
  - The `start` signal triggers the search, and the testbench waits for either:  
     - `complete_found` (valid search)  
     - `search_invalid` (key not found or empty tree)  
  - New inputs are asserted only after the previous search completes, ensuring sequential execution.  

### Output Validation: 

The testbench should be updated to add the following checker logic.

 - **Validating assertion of Control signals**:  The assertion of the control signals `complete_found` and `search_invalid` should be validated. Check if for a valid `search_key`, `complete_found` = 1 and `search_invalid` = 0, and for an invalid `search_key`, `search_invalid` = 1 and `complete_found` = 0. 
 
 - **Sorting Reference Model**: Use the reference model `sort_array` that sorts a given array. After the input array is sorted, match each element of the sorted array against the `search_key` to find the position of the `search_key` in the sorted array which should be validated against the `key_position` generated from the design.  

### Latency Validation:

- The testbench should verify the latency by counting the clock cycle right after the `start` signal is set and stop the count when either the `complete_found` signal or the `search_invalid` signal is asserted. The number of clock cycles between the `start` and `complete_found` or `search_invalid` signals should be checked against the expected latency. Due to the complex nature of the `search_binary_search_tree` design, it is difficult to calculate latency for different input scenarios. The testbench must, therefore, restrict the expected latency calculation to only some simple and worst-case scenarios (where BST is for right and left skewed trees, empty tree, a tree with only a root node and the keys to be searched (`search_key`) should only be the largest and the smallest value for that BST). The expected latency for these scenarios should be calculated as per the analysis mentioned in the section **Latency Analysis**

-----

### Simulation Control
- Execute the test cases using procedural blocks, monitoring the process with appropriate delays and synchronization methods.
- Use `$display` for logging results and `$error` for mismatches to facilitate debugging.

### Test Procedure

1. Initialization and Reset: An initial reset to the DUT before starting the test sequence is already applied.
2. Provide the given set of test cases as inputs to the design.
3. Use the reference sorting implementation on the provided `search_key` and the **BST** to find out if the `search_key` is present and, if yes, the position where the `search_key` is located based on its **position in the sorted array**
4. For a non-existing `search_key` in the BST, check if the `search_invalid` is set to 1 and the `complete_found` is set to 0. 
5. Validate the latency calculated against the expected latency only for the above-mentioned scenarios. 

## Deliverables
Provide a **complete SystemVerilog testbench** that effectively uses the existing testcases and includes logic that verifies the `search_binary_search_tree` module's functionality to ensure it correctly sorts the given input array provided in the test cases. 

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
