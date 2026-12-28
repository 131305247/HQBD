Complete the existing `sorting_engine` module given below to implement sorting using the **brick sort** algorithm.
Sorting should arrange the elements of the array in ascending order, such that the smallest element is at index 0 and the largest element is at index N−1.

**Brick Sort** (also known as **Odd-Even Sort**) is a simple comparison-based sorting algorithm that repeatedly alternates between comparing/swapping all “odd-even” index pairs and all “even-odd” index pairs. After each pass of pairwise comparisons, larger elements gradually “bubble” to the right and smaller elements “bubble” to the left, ensuring that enough iterations will fully sort the array. On **even-numbered passes**, the module compares and, if needed, swaps **even-odd** index pairs ((0,1), (2,3)) (compares elements at even-indexed positions with their immediate next neighbors). On **odd-numbered passes**, it compares and, if needed, swaps **odd-even** index pairs ((1,2), (3,4)) (compares elements at odd-indexed positions with their immediate next neighbors). Each pass is processed in multiple clock cycles: each clock cycle steps through the relevant pairs, performing one compare-and-swap per cycle. After finishing \(N\) passes, the array is guaranteed to be sorted.

**Algorithm Example:**  
Suppose we have the array \([14,12,13,15]\):

1. **Iteration 0, Even-Odd Pass**  
   - Compare indexes 0,1: \((15,13)\) → swap → \([14, 12, 15, 13]\)  
   - Compare indexes 2,3: \((12,14)\) → no swap → \([14, 12, 15, 13]\)

2. **Iteration 1, Odd-Even Pass**  
   - Compare indexes 1,2: \((15,12)\) → swap → \([14, 15, 12, 13]\)  

3. **Iteration 2, Even-Odd Pass**  
   - Compare indexes 0,1: \((13,12)\) → swap → \([14, 15, 13, 12]\)  
   - Compare indexes 2,3: \((15,14)\) → swap → \([15, 14, 13, 12]\)

4. **Iteration 3, Odd-Even Pass**  
   - Compare indexes 1,2: \((13,14)\) → no swap → \([15, 14, 13, 12]\)  

Now \([15,14,13,12]\) is sorted. It runs \(N\) passes to guarantee sorting.

---


**Parameters**
- `N`  (Default is 8, Greater than 0): Number of elements to sort
- `WIDTH`(Default is 8, Greater than 0): Bit-width of each input element

**Port List**
| Port Name               | Direction | Width          | Description                                                                                                                                                                                                                                                              |
|-------------------------|-----------|----------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `clk`                   | input     | 1 bit          | Main clock input. All operations occur on the rising edge of this signal.                                                                                                                                                                                                |
| `rst`                   | input     | 1 bit          | Active high, asynchronous reset. When asserted, resets the internal state machine and registers to their initial states.                                                                                                                                                 |
| `start`                 | input     | 1 bit          | Active high, pulse start signal to indicate that the input data is valid and that sorting should begin on the next clock cycle.                                                                                                                                          |
| `[N*WIDTH-1:0] in_data` | input     | N * WIDTH bits | Input data bus containing the entire unsorted array. Each element has WIDTH bits, and there are N elements.                                                                                                                                                              |
| `done`                  | output    | 1 bit          | Active high pulse, asserted for 1 clock cycle when the sorting is complete, indicating that `out_data` is now valid and stable. It will be set to 0 in case of a reset.                                                                                                  |
| `[N*WIDTH-1:0] out_data`| output    | N * WIDTH bits | Output data bus containing the sorted array. This is to be left uninitialized at reset and updated only when sorting a valid input is complete. Valid once `done` is asserted, and maintains previous values until the update from the next sorting operation completes. |

- **Output**: Once the sorting finishes, present the sorted array at the output port. This involves placing the sorted values back onto an output bus.
- Implement the brick sort algorithm using FSM.
- Assume that all the numbers will be non-negative integers.
- Assume `N` is an even integer.
---

### Latency Considerations
Total latency = (N * (N - 1)) / 2 + 4
Perform a single compare-and-swap operation per clock cycle (sequential approach):  
- 1 clock cycle for moving from `IDLE` state to `LOAD`.
- **1 clock cycle** to load the data.  
- Perform **\(N\) passes** to completely sort the array.  
  - Each **even-numbered pass** has N/2 comparisons and swaps.  
  - Each **odd-numbered pass** has N/2-1 comparisons and swaps.  
- Each comparison-and-swap takes **1 clock cycle**.
- **1 clock cycle** to transition to `DONE` state from the `SORT`.
- **1 clock cycle** to set the output sorted array and assert the `done` signal after sorting is complete.  

**Latency Example:**  
- \(N = 4\), \(WIDTH = 4\)  
- in_data = [0, 1, 2, 3]
- out_data = [3, 2, 1, 0]  
- **Latency = 10 clock cycles**  

```verilog
module sorting_engine #(
    parameter N = 8,     
    parameter WIDTH = 8  
)(
    input  wire                clk,
    input  wire                rst,
    input  wire                start,
    input  wire [N*WIDTH-1:0]  in_data,
    output reg                 done,
    output reg [N*WIDTH-1:0]   out_data
);
    localparam IDLE = 2'd0,
               LOAD = 2'd1,
               SORT = 2'd2,
               DONE = 2'd3;

    reg [1:0]  state, next_state;
    reg [WIDTH-1:0] data_array [0:N-1];
    reg [$clog2(N+1)-1:0] pass_cnt;
    reg [$clog2(N/2+1)-1:0] pair_idx;

    wire [$clog2(N/2+1)-1:0] pairs_in_this_pass;
    assign pairs_in_this_pass = (pass_cnt[0] == 1'b0) ? (N/2) : ( (N/2) > 0 ? (N/2) - 1 : 0 );
   
   //Insert code here to implement the Brick Sort Algorithm

endmodule
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
