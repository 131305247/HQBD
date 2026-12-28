Implement SystemVerilog Assertions (SVA) to validate the behaviour of the given `binary_search_tree_sort` module that processes an array of unsigned integers with a parameterizable size, ARRAY_SIZE (number of elements in the array, will be greater than 0) and sorts the array in ascending order via the Binary Search Tree (BST) algorithm. 

## Design Specification:

A BST is a data structure where each node has a key, and its left child contains keys less than or equal to the node, while its right child contains keys greater than the node and thereby constructs a tree. The algorithm organizes the integers into a binary search tree and traverses the tree to produce a sorted output array. The maximum data value possible for an element within the array can be set with the parameter DATA_WIDTH (width of a single element, greater than 0). Sorting arranges the elements of the array in ascending order, such that the smallest element is at index 0 and the largest element is at index ARRAY_SIZE-1. `sorted_out` holds the sorted array when the `done` signal asserts high. Both `done` and `sorted_out` are set to 0 after 1 clock cycle.

### Design Details

**Parameterization**

- **ARRAY_SIZE**: Specifies the number of elements in the input array.
  - Default: 15
- **DATA_WIDTH**: Specifies the bit-width of each array element.
  - Default: 32
 
**Inputs and Outputs**

**Inputs:**

- **clk**: Clock signal for synchronization. The design is synchronized to the positive edge of this clock.
- **reset**: Active-high asynchronous reset.When asserted, it immediately resets all outputs (**sorted_out** array and **done**) to zero.
- **start**: Active-high signal for 1 clock cycle to initiate the sorting process.
- **data_in [ARRAY_SIZE*DATA_WIDTH-1:0]**: The unsorted input array that will be sorted by the BST-based algorithm.

**Outputs:**

- **done**: An active high signal for 1 clock cycle indicates when the sorting operation is complete.
- **sorted_out [ARRAY_SIZE*DATA_WIDTH-1:0]**: The sorted array output in ascending order, such that the smallest element is at index 0 and the largest element is at index ARRAY_SIZE-1.

### Note: 
- An index or a node in the `left_child` or `right_child` is considered to be invalid or does not exist when all the bits are set to 1. 
- A left-skewed tree is a BST where every node only consists of a left_child and no right_child. 
- A right-skewed tree is a BST where every node only consists of a right_child and no left_child. 
- In the following section describing the required assertions, if `data_in` is referred to as sorted in ascending or descending order (reverse sorted), assume there are no duplicate keys.

## Assertions: 

1. Sorted data input results in the same array as input: When `data_in` is a sorted array in ascending order, the output `sorted_out` is the same as `data_in`.

2. Output array is always sorted: For any given `data_in`, the output `sorted_out` should be sorted in ascending order (with or without duplicate keys).
 
3. Duplicated data input results in the same array as input: When `data_in` consists of identical values across all nodes, the output `sorted_out` remains identical to `data_in`.
 
4. Total latency of the worst case scenarios: For worst-case scenarios, including left-skewed trees, right-skewed trees, and arrays with duplicate values, and when ARRAY_SIZE > 1, the total number of clock cycles from the moment `start` is asserted until `done` is set high is equal to ((ARRAY_SIZE - 1) * ARRAY_SIZE)/2 + 4 * ARRAY_SIZE + 5.

5. Latency for constructing a BST from an already sorted array (ascending order) and check the condition for the constructed right-skewed BST: 
   - When `data_in` is sorted in ascending order and ARRAY_SIZE > 1, the total latency for constructing the BST is ((ARRAY_SIZE - 1) * ARRAY_SIZE) / 2 + 2 * ARRAY_SIZE + 2 clock cycles.
   - The constructed BST must be a right-skewed tree where all the indices of the `left_child` are invalid, indicating that no left child exists, and at least one index of `right_child` is valid.

6.  Latency for constructing a BST from an already sorted array (ascending order) and check the condition for the constructed left-skewed BST: 
     - When `data_in` is sorted in descending order or is duplicated throughout and ARRAY_SIZE > 1, the total latency for constructing the BST is ((ARRAY_SIZE - 1) * ARRAY_SIZE) / 2 + 2 * ARRAY_SIZE + 2 clock cycles.
     - The constructed BST must be a left-skewed tree where all the indices of the `right_child` are invalid, indicating that no right child exists, and at least one index of `left_child` is valid.

7. Construction of the BST is complete when all the indices in the input array are traversed: When the tree is complete, all the indices of the `data_in` must be traversed (`input_index` is equal to ARRAY_SIZE).

8. Maximum depth of a sorted array: A sorted array forms a right-skewed tree. The maximum depth of `right_child` in the right-skewed BST is ARRAY_SIZE - 1. This depth is determined by index ARRAY_SIZE - 1 of `right_child` being invalid and index  ARRAY_SIZE - 2 of `right_child` being valid (as it implies all indices up to ARRAY_SIZE - 2 are valid).

9. Maximum depth of a reverse sorted or duplicated array: An array that is sorted in reverse order or containing identical keys, forms a left-skewed binary search tree (BST). The maximum depth of `left_child` in the left-skewed BST is ARRAY_SIZE - 1. This depth is determined by index ARRAY_SIZE - 1 of `left_child` being invalid and index  ARRAY_SIZE - 2 of `left_child` being valid (as it implies all indices up to ARRAY_SIZE - 2 are valid).

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
