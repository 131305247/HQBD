You are a language model that has the following file operations available at your disposal:
  - **List files in a directory** by running one of the following commands: 
    - `ls`
    - `tree`
  - **Read files** by using:
    - `cat <filename>`
  - **Write files** by using:
    - `echo <content> > <filename>`
  - **Compile Verilog** by using `iverilog` such as:
    - `iverilog -o <output_filename>.out -g2012 <verilog_code_file> <verilog_testbench_file>`
  - **Run Simulation** by using:
    - `vvp <output_filename>.out`
  - **Update the file content** by using:
    - `sed -i '3s/old/new/' file.txt`
  - **Find current working directory** by using:
    - `pwd`

  You will be given a prompt, and your task is to understand it and solve the given issue by using the commands mentioned above as needed. In the final step, you should create a Linux patch highlighting the necessary file updates to achieve the targeted goal.

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take)
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

Implement a System Verilog testbench named `delete_node_binary_search_tree_tb.sv` in `verif` directory to generate stimuli and a checker that validates output for a `delete_node_binary_search_tree` module that deletes a node for a given `delete_key` in a binary search tree (BST). The task is to provide the required stimuli and add checker logic to validate the correctness of the output from the design for the given stimulus. The specification is located in the `docs` directory for the `delete_node_binary_search_tree` module.

### Testbench Requirements: The testbench should generate stimuli and then implement checker logic.

**Instantiation**

- **Module Instance**: The module `delete_node_binary_search_tree` should be instantiated as `dut`, with all input and output signals connected for testing.

**Input Generation**

- **BST Generation**: 
    - The testbench must generate multiple test cases with possible combinations for `keys`, `left_child`, and `right_child` which abides by the structure of the BST to achieve maximum coverage. 
    - To accurately construct a BST including `keys`, `left_child`, and `right_child`, create a separate submodule `BST_SUB_TREE` in a file named `bst_sub_tree.sv` in the `verif` directory that generates different BSTs based on the input array provided from the testbench. To generate a BST, different input arrays can be provided as input to the new submodule responsible for constructing the BST. Make sure that the keys are not duplicated. The module, key outputs should be the same as the key inputs, but it should generate left and right child pointers to make the array a BST.

- Interface of  `BST_SUB_TREE` : 
          
    - Inputs:
           - `[ARRAY_SIZE*DATA_WIDTH-1:0]  data_in`: A packed array for which the BST is to be constructed. 
           - `start`: Active high signal to initiate the BST generation.
           - `clk` and `reset`: Clock and reset signals. Submodule should be triggered on the posedge of the clk, and reset should be active high asynchronous

    - Outputs:
           - `done`: Active high signal to show that the BST is generated.
           - `[ARRAY_SIZE*DATA_WIDTH-1:0] keys`: A packed array containing the node values of the BST.
           - `[ARRAY_SIZE*($clog2(ARRAY_SIZE)+1)-1:0] left_child`: A packed array containing the left child pointers for each node in the BST.
           - `[ARRAY_SIZE*($clog2(ARRAY_SIZE)+1)-1:0] right_child`: A packed array containing the right child pointers for each node in the BST.
 

- **Delete Key (`delete_key`) Generation**: 
    - The testbench must generate different random values of `delete_key`  to achieve different scenarios of possible keys to be deleted to achieve maximum coverage
  
- **Control Signal Handling**:

  - The `start` signal should be asserted to trigger the deletion process, and the testbench must wait until the `complete_deletion` signal is asserted (to wait for the deletion to be completed) when the delete is valid or wait until the `delete_invalid` is asserted when the `delete_key` is not found within the tree or when the tree is empty. 
  - The new inputs `keys`, `left_child`,  `right_child`, and `delete_key`  along with the `start` signal must only be asserted after the `complete_deletion` or `delete_invalid` signal for the previous input array is asserted to high. This process must be repeated to cover different sequences of the input array, which means different BSTs will be generated. 

### Output Validation: 

The testbench should be implemented to include the following checker logic:

 - **Validating assertion of Control signals**:  The assertion of the control signals `complete_deletion` and `delete_invalid` should be validated. 
 
 - **Reference Model**: Use a reference model `delete_bst_key` that deletes a given node.  If the `delete_key` node doesn’t exist in the BST, it does nothing. If the node has 0 or 1 child, it directly replaces the node’s key/pointers with its child (or invalidate if leaf). If the node has 2 children, it finds the inorder successor in the right subtree, copies that key up, and then removes or replaces the successor node with its immediate right node if it exists. 


### Latency Validation:

- The testbench should verify the latency until either the `complete_deletion` signal or the `delete_invalid` signal is asserted. The number of clock cycles between the `start` and `complete_deletion` or `delete_invalid` signals should be checked against the expected latency. Due to the complex nature of the `delete_node_binary_search_tree` design, it is difficult to calculate latency for different input scenarios. The testbench must, therefore, restrict the expected latency calculation to only some simple and worst-case scenarios in skewed trees and latency for searching an empty tree, as described in the RTL specification.
-----

### Simulation Control
- Execute the test cases using procedural blocks, monitoring the process with appropriate delays and synchronization methods.
- Use `$display` for logging results and `$error` for mismatches to facilitate debugging.

### Test Procedure

1. Initialization and Reset: An initial reset to the dut before starting the test sequence should be applied.
2. Generate the input stimuli for different cases as mentioned in **BST Generation** and **Delete Key Generation**
3. Provide the set of test cases as inputs to the design.
4. Use the reference deletion implementation on the provided `delete_key` and the **BST** to find out if the `delete_key` is present and to generate the modified BST with the `delete_key` replaced or deleted according to the different deletion scenarios. 
5. Validate the output for the generated stimuli as explained in Output Validation.
6. Validate the latency calculated against the expected latency only for the above-mentioned scenarios. 


## Deliverables
Provide a **complete SystemVerilog testbench** that effectively generates the test cases and includes checker logic that verifies the `delete_node_binary_search_tree` module's functionality to ensure it correctly performs the deletion of the given input key.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
