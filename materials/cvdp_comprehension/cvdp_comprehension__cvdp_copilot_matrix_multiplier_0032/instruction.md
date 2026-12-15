Identify the block of code in the `tb_matrix_multiplier` testbench that matches the description given below. Provide the answer only using 3 code blocks relevant to the given description.

Description:
The testbench provides two modes of input delivery: full-rate inputs (every clock cycle) and random delays. 
- It ensures delivery happens in one of these modes
- Uses queues to store the input matrices and their corresponding output matrices, 
- Later verifies the design outputs in the queue against the computed expected results in the queue.