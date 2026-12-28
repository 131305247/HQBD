Add **SystemVerilog Assertions (SVA)** to validate the behavior of the `sorting_engine` module. The assertions should ensure that the module accurately implements the Bitonic sort algorithm.

## **RTL Design Overview**  

**Bitonic Sort** is a comparison-based sorting algorithm particularly suited for hardware (e.g., FPGAs, ASICs) and parallel architectures. It constructs sequences that are “bitonic”.
- A bitonic sequence is a list of numbers that first increases and then decreases (or vice versa). This means that there exists an index i such that all elements before i are in ascending order, and all elements after i are in descending order.

## Algorithm Steps

Below is an outline of how bitonic sort proceeds for \( N = 2^k \) elements:

1. **Construct Bitonic Subsequences**  
   - Recursively form smaller sorted subsequences. The algorithm arranges them so that one subsequence is sorted in ascending order and the other in descending order, thereby forming a **bitonic** sequence.

2. **Bitonic Merge**  
   - Once a sequence is bitonic, it can be fully sorted (in ascending or descending order) by a cascade of compare-and-swap operations that progressively reduce the bitonic sequence length until the entire array is sorted.

3. **Recursive / Iterative Stages**  
   - If we’re dealing with ( N ) elements, we typically have (log_2(N)) stages of building bitonic sequences and (log_2(N)) stages of merging. In hardware, this often translates to a series of **pipeline** stages, each performing some pattern of compare-swap pairs.


### **Key Components of the Module**       

**Parameters**
- `WIDTH`(Default is 8, Greater than 0): Bit-width of each input element

**Port List**
| Port Name               | Direction | Width          | Description                                                                                                                                                                                                                                                              |
|-------------------------|-----------|----------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `clk`                   | input     | 1 bit          | Main clock input. All operations occur on the rising edge of this signal.                                                                                                                                                                                                |
| `rst`                   | input     | 1 bit          | Active high, asynchronous reset. When asserted, resets the internal state machine and registers to their initial states.                                                                                                                                                 |
| `start`                 | input     | 1 bit          | Active high, pulse start signal to indicate that the input data is valid and that sorting should begin on the next clock cycle.                                                                                                                                          |
| `[8*WIDTH-1:0] in_data` | input     | 8 * WIDTH bits | Input data bus containing the entire unsorted array. Each element has WIDTH bits, and there are 8 elements.                                                                                                                                                              |
| `done`                  | output    | 1 bit          | Active high pulse, asserted for 1 clock cycle when the sorting is complete, indicating that `out_data` is now valid and stable. It will be set to 0 in case of a reset.                                                                                                  |
| `[8*WIDTH-1:0] out_data`| output    | 8 * WIDTH bits | Output data bus containing the sorted array. This is initialized to 0 at reset and updated only when sorting a valid input is complete. Valid once `done` is asserted, and maintains previous values until the update from the next sorting operation completes.         |

- Assume that all the numbers will be non-negative integers.
---

### Latency Considerations

Total latency = 9
  
- **Output**: Once the sorting finishes, the sorted array is presented at the output port. This involves placing the sorted values back onto an output bus.

## **Assertion Details**  
The assertions should verify the following conditions:  
- **Bitonic Sequence formation:** Verify a bitonic sequence is formed at the correct step.
- **Bitonic sequence sorting:** Verify the bitonic sequence is correctly sorted when done is high.
- **One-cycle done pulse and only after `DONE` state:** The done signal should be high for only one clock cycle and only after `DONE` state.
- **Sort latency:** Make sure the module latency is correct.
- **State sequence:** After a 'start' is asserted in `cycle` clock cycle, the state machine must follow this sequence: `cycle`+1: SETUP, `cycle`+2: SORT, and `cycle`+8: DONE.

## **Expected Behavior**  
If any of the assertions fail, they should generate an **error message** indicating the incorrect behavior.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
