Find the corresponding section of the testbench code that implements all the edge case tests described in the section from "Edge Case Testing" section of `test_plan_phase_rotation` as follows: 

### 2. **Edge Case Testing**

**Objective**: Validate the module under extreme and boundary conditions.

**Steps**:
- Test cases:
  - **All Zeros**: Verify that all outputs are zero when inputs are zero.
    - Example: `i_data_re = 8'sd0`, `i_data_im = 8'sd0`, `i_cos = 8'sd0`, `i_sin = 8'sd0`.
  - **Maximum and Minimum Values**:
    - `i_data_re = 8'sd127`, `i_data_im = -8'sd128`, `i_cos = 8'sd127`, `i_sin = -8'sd128`.
  - **Alternating Signs**: Inputs with alternating sign patterns.
    - Example: `i_data_re = 8'sd127`, `i_data_im = -8'sd128`, `i_cos = 8'sd-128`, `i_sin = 8'sd127`.

**Expected Coverage**:
- Handling of maximum/minimum values without overflow.
- Correct operation for edge patterns.