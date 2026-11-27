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
  - **Find current working directory** by using:
    - `pwd`
  - **Update the contents of a text file from a old content to new content**
    - `sed -i  "line_number s/old_statement/new_statement/" file.sv`
  - **To access a specific line of the file**
     - `awk 'NR==line_number' file_name.sv`

You will be given a prompt and your task is to understand it and solve the given issue by using the above-mentioned commands as needed. In the final step, you should create a Linux patch to highlight the necessary file updates to achieve the targeted goal.

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take)
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

Extend the existing RTL folder that includes `Min_Hamming_Distance_Finder`(`rtl/Min_Hamming_Distance_Finder.sv`) , `Data_Reduction`(`rtl/Data_Reduction.sv`), and `Bitwise_Reduction` (`rtl/Bitwise_Reduction.sv`) to add a new top-level module named `Adaptive_Binary_Pattern_Classifier`. This new module has to integrate Hamming distance-based matching, Gray-code-like feature extraction, and input uniformity detection into a single design suitable for binary pattern classification. The design reuses the existing Min_Hamming_Distance_Finder, Data_Reduction, and Bitwise_Reduction modules and adds configurable parameters for data width, reference count, and label width. The following files are to be present in `rtl` directory.

- `rtl/Bitwise_Reduction.sv`
- `rtl/Data_Reduction.sv`
- `rtl/Bit_Difference_Counter.sv`
- `rtl/Min_Hamming_Distance_Finder.sv`
- `rtl/Adaptive_Binary_Pattern_Classifier.sv`

---

## Key Module: `Adaptive_Binary_Pattern_Classifier`

### Purpose

Performs binary input classification by comparing an input vector against a set of reference vectors using Hamming distance, extracting a set of bitwise features, and checking for uniformity. Outputs include the predicted label from the closest match, distance, match index, features, and uniformity status.

### Parameters

- `BIT_WIDTH`: Defines the width of each input and reference pattern in bits, with a default value of 8. This must be a positive integer greater than or equal to 1.
- `REFERENCE_COUNT`: Defines the number of reference patterns used for comparison, with a default value of 8. This must be a positive integer greater than or equal to 1.
- `LABEL_WIDTH`: Defines the bit-width of the output label associated with each reference pattern, with a default value of 4. This must be a positive integer sufficient to represent all unique labels.
---

### Inputs

- `input_query [BIT_WIDTH-1:0]`: A binary vector representing the input pattern to be classified. Its width is defined by the parameter BIT_WIDTH.
- `reference_data [REFERENCE_COUNT*BIT_WIDTH-1:0]`: A concatenated array of binary reference patterns. Each reference is BIT_WIDTH bits wide, and there are REFERENCE_COUNT references.
- `reference_labels [REFERENCE_COUNT*LABEL_WIDTH-1:0]`: A concatenated array of class labels corresponding to each reference pattern. Each label is LABEL_WIDTH bits wide, and there are REFERENCE_COUNT labels.

---

### Outputs

- `predicted_label [LABEL_WIDTH-1:0]`: The output label corresponding to the reference pattern that best matches the input_query. The label is LABEL_WIDTH bits wide.
- `min_distance [$clog2(BIT_WIDTH+1)-1:0]`: The minimum Hamming distance between the input_query and all reference patterns. Its width is calculated as the ceiling of log₂(BIT_WIDTH+1) to accommodate the maximum possible distance.
- `match_index [$clog2(REFERENCE_COUNT)-1:0]`: The index of the reference pattern which has the minimum Hamming distance to the input_query. Its width is determined by the ceiling of log₂(REFERENCE_COUNT).
- `bitwise_features [BIT_WIDTH-1:0]`: A set of features extracted by performing a bitwise XOR between the original input_query and its 1-bit right-shifted version, resulting in a BIT_WIDTH-bit output.
- `is_input_uniform`: A single-bit flag indicating whether all bits in `input_query` are uniform. A high signal indicates that the input is uniform.

---

### Functional Description

#### Best Match Identification:
- The module instantiates the `Min_Hamming_Distance_Finder` to calculate the Hamming distance between the `input_query` and each reference in `reference_data`. The module produces both the best match index (`match_index`) and the associated minimum distance (`min_distance`).

#### Label Prediction:
- Using the best match index generated by the Hamming distance module, the corresponding label is selected from `reference_labels` and output as `predicted_label`.

#### Bitwise Feature Extraction:
- The `input query` is shifted right by one bit. The module then applies the `Data_Reduction` block with a 2-input XOR reduction on the concatenated original and shifted vectors. The result is provided as `bitwise_features`, representing extracted Gray-coded features.

#### Uniformity Check:
- The module uses a `Bitwise_Reduction` block performing an AND reduction on the original input_query bits to set the `is_input_uniform` flag. This flag indicates if all bits of the input are uniform.

---

## Example Operation

**Input:**
- `input_query` = `8'b11001100`
- `reference_data` = `{8'b11001101, 8'b10011001, 8'b11110000, 8'b11001110}`
- `reference_labels` = `{4'b0001, 4'b0010, 4'b0011, 4'b0100}`

**Expected Outputs:**
- `predicted_label` = `4'b0001`
- `min_distance` = `1`
- `match_index` = `0`
- `bitwise_features` = `8'b10101010` 
- `is_input_uniform` = `0` 

## Testbench Implementation:

### Testbench File: 
- Create a SystemVerilog testbench (`tb_Min_Hamming_Distance_Finder.sv`) that generates stimulus only and save it in the verif directory.

### Module Instance:
- Instantiate the Adaptive_Binary_Pattern_Classifier module as uut (Unit Under Test) within the testbench. The module should be parameterized with BIT_WIDTH, REFERENCE_COUNT, and LABEL_WIDTH, and properly wired to the testbench signals.

### Tasks:
- Implement reusable and clearly defined tasks to drive different stimulus scenarios for verifying the classifier module's functionality. The tasks should include the following:

#### 1. Corner Case Testing Task 
- Test various edge-case scenarios to validate correctness and robustness:
   - Scenario 1: All references are identical to the input query (expected minimum Hamming distance = 0).
   - Scenario 2: All references are completely different from the input (maximum possible distance).
   - Scenario 3: Only one reference perfectly matches the input.
   - Scenario 4: Two or more references result in tied minimum Hamming distances.
   - Scenario 5: Input query is all zeros with nonzero reference patterns.

- Each scenario should include structured logging using a custom task that prints query, reference data, labels, predicted label, computed distance, match index, and feature vector.

#### 2. Feature Extraction & Uniformity Testing Task 
- Test feature logic that computes the bitwise Gray code and detects uniform input patterns:
   - Test 1: Input is all 1s – check that is_input_uniform is high.
   - Test 2: Input is all 0s – check expected behavior of bitwise_features and is_input_uniform.
- Each test prints status messages and confirms logic correctness through readable output.

#### 3. Randomized Testing Task 
- Randomly generate input queries, reference vectors, and labels to stimulate the module under varied conditions:
- Run at least 50 randomized test cases.
- For each case:
   - Randomize input_query.
   - Generate and assign random values to reference_data and reference_labels.
   - Optionally track the expected minimum Hamming distance and index to cross-check correctness.
   - Print detailed output for review using the print task.

#### 4. Structured Input Application Task 
- Provide a reusable task for consistent and informative logging of test case details. The task should display the following:
  - Query vector.
  - Each reference's data and associated label.
  - Output from the DUT: predicted label, index of closest match, minimum Hamming distance.
  - Feature extraction result and uniformity detection flag.

### Test Execution Control:
- Start simulation by displaying a header.
- First call the Corner Case Testing Task.
- Then invoke the feature extraction & uniformity testing task.
- Follow with a loop calling the randomized testing task repeatedly.
- End simulation cleanly using $finish after completing all stimulus.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
