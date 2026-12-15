Identify the testbench code section that covers the following test plan topic.

### 3. **Miss Behavior**
   - **Objective**: Verify replacement logic and counter initialization on cache misses.
   - **Test Conditions**:
     1. Trigger a miss by accessing a way with a miss (`~hit`) signal.
     2. Test with counters set to various values across all ways.
   - **Expected Results**:
     - The least frequently used way (the way with the smallest counter) is selected for replacement.
     - In case of a tie, the lower-index way is selected.
     - The counter for the replaced way is set to `1`.