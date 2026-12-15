Complete the given partial SystemVerilog code for the `pseudo_lru_tree_policy` module. This module implements a strict Pseudo Least Recently Used (PLRU) policy for cache replacement in a set-associative cache using a tree-based approach.

# Module Name: `pseudo_lru_tree_policy`

## Specifications

### Parameters
- **NWAYS**: Number of ways in the cache (default: 4). Must be a power of 2 and at least 4.
- **NINDEXES**: Number of indexes in the cache (default: 32). Must be a power of 2.

### Ports

| Port Name       | Direction | Size                          | Description                                           |
|------------------|-----------|-------------------------------|-------------------------------------------------------|
| `clock`         | Input     | 1 bit                         | Clock signal (rising edge)                           |
| `reset`         | Input     | 1 bit                         | Asynchronous reset signal, active high               |
| `index`         | Input     | `ceil(log2(NINDEXES))` bits   | Index to select the cache set                        |
| `way_select`    | Input     | `ceil(log2(NWAYS))` bits      | Cache way selected for access                        |
| `access`        | Input     | 1 bit                         | Signal indicating a cache access                     |
| `hit`           | Input     | 1 bit                         | Signal indicating a cache hit                        |
| `way_replace`   | Output    | `ceil(log2(NWAYS))` bits      | Way selected for replacement                         |

---

## Functionality

1. **Data Structure**
   - Each index in the cache is associated with a **recency tree**, stored in the `recency` array:
     - The size of the `recency` array is `NWAYS-1` bits per index. This structure encodes the Pseudo-LRU decision tree for each cache set.
     - The Pseudo-LRU tree tracks the order of access for each way in the cache, approximating the least recently used (LRU) replacement policy.

2. **Initialization (Reset Behavior)**
   - During reset, all bits of the `recency` tree for each index are initialized to `0`.

3. **Cache Access (Hit or Miss)**
   - On **cache hit**:
     - The `recency` tree of the accessed index is updated to reflect the access. Specifically, the path corresponding to the accessed way (`way_select`) is updated in the `recency` tree to mark it as most recently used.
   - On **cache miss**:
     - The **Pseudo-LRU way** (identified by the current state of the `recency` tree) is selected for replacement (`way_replace`).
     - The `recency` tree is then updated to reflect that the replaced way has become the **most recently used**.

4. **Replacement Logic**
   - The logic to determine the least recently used (LRU) way uses the `slot_select_pseudo_lru_tree` submodule.
   - The submodule traverses the `recency` tree for the specified index to output the least recently used way (`way_replace`).
   - To find the **most recently used (MRU) way**, the traversal order is the **opposite direction of the Pseudo-LRU traversal**. This ensures the tree correctly identifies the most recently used way after an update.

5. **Single-Cycle Latency**
   - All operations (hit or miss updates, replacement logic) must be performed within a single clock cycle.

6. **Behavior for Input Validity**
   - Inputs such as `way_select` and `index` are guaranteed to be valid.
   - The module assumes all bits of `way_select` and `index` are used, as they are sized appropriately (`ceil(log2(NWAYS))` and `ceil(log2(NINDEXES))`, respectively).

---

## Provided Code

Below is the partially implemented SystemVerilog code, which includes the `recency` array declaration, reset logic, and placeholders for the logic to compute `recency_updated` and replacement logic:

```systemverilog
module pseudo_lru_tree_policy #(
    parameter NWAYS = 4,
    parameter NINDEXES = 32
)(
    input clock,
    input reset,
    input [$clog2(NINDEXES)-1:0] index,
    input [$clog2(NWAYS)-1:0] way_select,
    input access,
    input hit,
    output [$clog2(NWAYS)-1:0] way_replace
);

    localparam int unsigned NBITS_TREE = NWAYS - 1;

    // Recency array to track next way to be replaced
    reg [NBITS_TREE-1:0] recency [NINDEXES-1:0];

    wire [NBITS_TREE-1:0] recency_updated;
    wire [$clog2(NWAYS)-1:0] pseudo_lru_slot;

    integer i;

    // Sequential logic for reset and recency updates
    always_ff @ (posedge clock or posedge reset) begin
        if (reset) begin
            for (i = 0; i < NINDEXES; i++) begin
                recency[i] <= NBITS_TREE'(0);
            end
        end else begin
            if (access) begin
                recency[index] <= recency_updated;
            end
        end
    end

    // Implement the code for recency_updated wire

    
    // Select the Pseudo LRU slot
    slot_select_pseudo_lru_tree #(
        .NWAYS (NWAYS)
    ) slot_select_unit (
        .array (recency[index]),
        .index (pseudo_lru_slot)
    );

    assign way_replace = pseudo_lru_slot;

endmodule : pseudo_lru_tree_policy

module slot_select_pseudo_lru_tree #(
    parameter NWAYS = 4
)(
    input [NWAYS-2:0] array,
    output logic [$clog2(NWAYS)-1:0] index
);

    localparam int unsigned MAX_DEPTH = $clog2(NWAYS);

    integer depth;
    logic [$clog2(NWAYS)-1:0] step;
    logic direction;

    always_comb begin
        // Find the Pseudo LRU way index
    end

endmodule : slot_select_pseudo_lru_tree
```

---

## Expected Enhancements

1. **Recency Array Update Logic**
   - Implement the logic to update the recency array and assign it to the `recency_updated` wire:
     - For a **hit**, traverse the tree and update the path corresponding to `way_select` to mark it as most recently used.
     - For a **miss**, update the tree to reflect that the replaced way has become the most recently used.

2. **Way Replacement Logic**
   - Implement the `slot_select_pseudo_lru_tree` module to traverse the Pseudo-LRU tree and find the LRU way (`way_replace`).

3. **Single-Cycle Latency Guarantee**
   - Ensure all updates to the `recency` array and the replacement logic operate within one clock cycle.

4. **Comment Placement**
   - Add structured comments for readability, e.g., `// Update recency tree for hit` and `// Update tree to mark replaced way as MRU`.

---

## Binary Tree Data Structure and Traversal Algorithm

The binary tree structure used in this algorithm is logically represented in a linear array format to simplify hardware implementation. Here's how the tree maps to the linear array input:

### Tree-to-Array Mapping

1. **Tree Levels and Nodes**:
   - A binary tree with \(	exttt{NWAYS}\) leaves has \(\log_2(	exttt{NWAYS})\) levels.
   - Each level contains \(2^i\) nodes at depth \(i\) (where \(i\) starts at 0 for the root level).
   - The total number of internal nodes in the tree is \(	exttt{NWAYS} - 1\), corresponding to the size of the input array.

2. **Index Calculation**:
   - The nodes in the tree are mapped to the array sequentially, level by level.
   - The index of a node at depth \(d\) and position \(p\) (0-based) is given by:
     \[
     	exttt{array\_index} = (2^d - 1) + p
     \]
     - \((2^d - 1)\) gives the starting index of the nodes at depth \(d\).
     - \(p\) represents the position of the node within its level.

3. **Example**:
   - For \(	exttt{NWAYS} = 4\), the binary tree has 3 nodes (\(	exttt{NWAYS} - 1 = 3\)):
     - Depth 0: 1 node (root) → Index 0 in the array.
     - Depth 1: 2 nodes → Indices 1 and 2 in the array.

   - The array representation of the tree would be \(	exttt{[root, left child, right child]}\).

4. **Traversal Using the Array**:
   - During traversal, the algorithm calculates the array index of the current node at each depth based on the traversal step.
   - The index formula \((2^d - 1) + 	exttt{current\_position}\) ensures the correct node is accessed in the linear array for any depth.

5. **MRU Traversal**:
   - To find the **most recently used (MRU) way**, the traversal order is the **opposite direction of the Pseudo-LRU traversal**. This ensures the tree correctly identifies the most recently used way after an update.

### Why Map the Tree to an Array?

1. **Efficiency**:
   - A linear array eliminates the need for pointers or complex data structures, making it ideal for hardware implementation.

2. **Compact Representation**:
   - Only internal nodes are stored in the array, reducing the memory footprint.

3. **Direct Access**:
   - The index formula enables quick computation of the location of any node, ensuring efficient traversal.

By mapping the binary tree into a linear array, the algorithm simplifies hardware design and allows efficient navigation of the pseudo-LRU structure.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
