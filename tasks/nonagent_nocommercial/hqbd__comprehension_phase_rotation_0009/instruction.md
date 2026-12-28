Find the corresponding section in the testbench code (`tb_phase_rotation`) that performs a golden model and provide the expected outputs for the DUT based on the following section of the `test_plan_phase_rotation` test plan:

### 5. **Golden Model Verification**

**Objective**: Develop a Golden Model to serve as a reference for comparing the outputs of the Design Under Test (DUT). This ensures that the `phase_rotation` module produces accurate results under all conditions.

**Steps**:
- Implement a software-based Golden Model using a high-level programming language (e.g., Python, MATLAB, or C++).
- The Golden Model should compute `expected_re ` and `expected_im` based on the same mathematical operations performed in the DUT:
  - **Real part**: `expected_re = (i_cos * i_data_re) - (i_sin * i_data_im)`
  - **Imaginary part**: `expected_im = (i_sin * i_data_re) + (i_cos * i_data_im)`
- Use the same parameter configurations (`NBW_IN_DATA`, `NBW_COS`, etc.) as the DUT to ensure consistency.
- For each test case:
  1. Provide inputs to both the Golden Model and the DUT.
  2. Compare the outputs of the DUT (`o_data_re`, `o_data_im`) with those from the Golden Model.

**Expected Coverage**:
- Validate the functional correctness of the DUT against a mathematically accurate and independently verified model.
- Cover all test categories: directed, edge case, random, and parameterized tests.

**Golden Model Outputs**:
- **`expected_re`**: Reference value for the real part of the output.
- **`expected_im`**: Reference value for the imaginary part of the output