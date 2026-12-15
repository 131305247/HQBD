Complete the existing `sorting_engine` module given below to implement sorting using the **Counting sort** algorithm.
Sorting should arrange the elements of the array in ascending order, such that the smallest element is at index 0 and the largest element is at index N−1.

**Counting sort** is a non-comparison-based sorting algorithm. It is particularly efficient when the range of input values is small compared to the number of elements to be sorted. The basic idea behind Counting sort is to count the frequency of each distinct element in the input array and use that information to place the elements in their correct sorted positions.

---

**Algorithm Example:**  
- Suppose we have the following input array 
    - N=4, WIDTH=4
    - in_data = [14,12,12,15]

Steps:
- Find out the maximum element from the given array. This determines the size of the count_array.

    - data_array = in_data = [14,12,12,15] 
    - max_val = 15.

- Create a count_array of size max_val + 1 (16 in this case). 
- For each element in the input array, increment the value at the index corresponding to the element in the count_array. 

    - count_array = [1,1,0,2,0,0,0,0,0,0,0,0,0,0,0,0].

- Transform the count_array into a cumulative sum array by updating each index in the count_array so it represents the cumulative sum of counts up to that index. This transformation lets each index represent the position of the next occurrence of that value in the sorted array.

    - count_array = [4,3,2,2,0,0,0,0,0,0,0,0,0,0,0,0].

- Iterate from the end of the input array to the start (MSB to LSB) because traversing the input array from the end preserves the order of equal elements, which eventually makes this sorting algorithm stable. Update  as below:

    - out_array[ count_array[ data_array[i] ] – 1] = data_array[i]. 
    - count_array[ data_array[i] ]  = count_array[  data_array[i] ] - 1.

For i=3
out_array = [ , 14, , ] 
count_array = [4,2,2,2,0,0,0,0,0,0,0,0,0,0,0,0]

For i=2
out_array= [ , 14, 12, ] 
count_array= [4,2,2,1,0,0,0,0,0,0,0,0,0,0,0,0]

For i=1
out_array= [ , 14, 12, 12] 
count_array= [4,2,2,0,0,0,0,0,0,0,0,0,0,0,0,0]

For i=0
out_array= [ 15, 14, 12, 12] 
count_array= [3,2,2,0,0,0,0,0,0,0,0,0,0,0,0,0]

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
| `[N*WIDTH-1:0] out_data`| output    | N * WIDTH bits | Output data bus containing the sorted array. On reset this takes the value of 0 and is updated only when sorting a valid input is complete. Valid once `done` is asserted, and maintains previous values until the update from the next sorting operation completes.     |

- **Output**: Once the sorting finishes, present the sorted array at the output port. This involves placing the sorted values back onto an output bus.
- Implement the Counting sort algorithm using FSM.
- Assume that all the numbers in the in_data to be sorted will be non-negative integers.
- Assume `N` is a positive integer.

---

### Latency Considerations
Total latency = 4*(N+1) + max_val + 4

Latency breakdown is as explained below:  
- 1 clock cycle for moving from `S_IDLE` state to `S_LOAD_INPUT`.
- N clock cycles to load the data.  
- 1 clock cycle to transition from `S_LOAD_INPUT` to `S_FIND_MAX`.
- N clock cycles to find the maximum value in the array of `N` elements.  
- 1 clock cycle to transition from `S_FIND_MAX` to `S_COUNT`.
- N clock cycles to build the histogram of all values.  
- 1 clock cycle to transition from `S_COUNT` to `S_PREFIX_SUM`.
- max_val clock cycles to build cumulative histogram.
- 1 clock cycle to transition from `S_PREFIX_SUM` to `S_BUILD_OUTPUT`.
- N clock cycles to assign values starting from MSB to their correct positions for the final output.
- 1 clock cycle to transition from `S_BUILD_OUTPUT` to `S_COPY_OUTPUT`.
- 1 clock cycles to convert final output to the format as required by the output port (unpacked to packed array conversion) and to transition from `S_COPY_OUTPUT` to `S_DONE`.
- 1 clock cycle to transition from `S_DONE` to `S_IDLE` and assert the done output.

**Latency Example:**  
- (N = 4), (WIDTH = 4)  
- in_data = [0, 1, 2, 3]
- out_data = [3, 2, 1, 0]  
- **Latency = 27 clock cycles**  

---

```verilog
module sorting_engine #(
    parameter N = 8,          // number of elements to sort
    parameter WIDTH = 8       // bit-width of each element
)(
    input  wire                clk,
    input  wire                rst,
    input  wire                start,
    input  wire [N*WIDTH-1:0]  in_data,
    output reg                 done,
    output reg [N*WIDTH-1:0]   out_data
);

    //-----------------------------------------------------
    // State machine definitions
    //-----------------------------------------------------
    localparam [3:0]
        S_IDLE         = 4'd0,
        S_LOAD_INPUT   = 4'd1,
        S_FIND_MAX     = 4'd2,
        S_COUNT        = 4'd3,
        S_PREFIX_SUM   = 4'd4,
        S_BUILD_OUTPUT = 4'd5,
        S_COPY_OUTPUT  = 4'd6,
        S_DONE         = 4'd7;

    //-----------------------------------------------------
    // Registered signals (updated in sequential always)
    //-----------------------------------------------------
    reg [3:0]           current_state;
    reg [WIDTH-1:0]     data_array [0:N-1];
    reg [WIDTH-1:0]     out_array  [0:N-1];
    reg [$clog2(N):0]   count_array[0:(1<<WIDTH)-1];

    reg [WIDTH-1:0]     max_val;
    reg [$clog2(N):0]   load_cnt;
    reg [$clog2(N):0]   find_cnt;
    reg [$clog2(N):0]   count_cnt;
    reg [WIDTH-1:0]     prefix_cnt;
    reg [$clog2(N):0]   build_cnt;
    reg [$clog2(N):0]   copy_cnt;

    //-----------------------------------------------------
    // Wires/reg for "next" values (computed combinationally)
    //-----------------------------------------------------
    reg [3:0]           next_state;

    // Arrays get "shadow copies" for combinational updates
    reg [WIDTH-1:0]     next_data_array [0:N-1];
    reg [WIDTH-1:0]     next_out_array  [0:N-1];
    reg [$clog2(N):0]   next_count_array[0:(1<<WIDTH)-1];

    reg [WIDTH-1:0]     next_max_val;
    reg [$clog2(N):0]   next_load_cnt;
    reg [$clog2(N):0]   next_find_cnt;
    reg [$clog2(N):0]   next_count_cnt;
    reg [WIDTH-1:0]     next_prefix_cnt;
    reg [$clog2(N):0]   next_build_cnt;
    reg [$clog2(N):0]   next_copy_cnt;

    reg                 next_done;
    reg [N*WIDTH-1:0]   next_out_data;
    integer rev_idx;
    reg [WIDTH-1:0] val;
    reg [$clog2(N):0] pos;

    integer i;
    always @(*) begin
    // Insert code here to implement the combinational logic for the FSM of the Counting sort algorithm.
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // synchronous reset
            current_state <= S_IDLE;
            done          <= 1'b0;
            out_data      <= {N*WIDTH{1'b0}};
            max_val       <= {WIDTH{1'b0}};

            load_cnt      <= 0;
            find_cnt      <= 0;
            count_cnt     <= 0;
            prefix_cnt    <= 0;
            build_cnt     <= 0;
            copy_cnt      <= 0;

            // Clear arrays
            for (i = 0; i < N; i = i + 1) begin
                data_array[i] <= {WIDTH{1'b0}};
                out_array[i]  <= {WIDTH{1'b0}};
            end
            for (i = 0; i < (1<<WIDTH); i = i + 1) begin
                count_array[i] <= {($clog2(N)+1){1'b0}};
            end

        end else begin
        // Insert code here to implement the sequential logic for the FSM of the Counting sort algorithm.
        end
    end
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
