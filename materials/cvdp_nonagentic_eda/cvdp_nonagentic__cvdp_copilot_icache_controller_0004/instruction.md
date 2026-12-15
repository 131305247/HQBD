Can you generate SystemVerilog assertions to validate the behavior and specifications of the `instruction_cache_controller` module based on the design specifications provided? Below are the module details and design requirements for assertion development.

## **Interface**

### **Inputs**
- **clk**: The clock signal ensures all sequential operations are synchronized and triggers updates on the rising edge.
- **rst**: The active-high asynchronous reset signal initializes all states and outputs to their default values immediately when asserted.
- **io_mem_ready**: A 1-bit handshake signal from memory indicating that the memory is ready to accept a request or provide data.
- **l1b_addr [17:0]**: An 18-bit address input from the L1 cache, where the higher 9 bits represent the tag for validation and the lower 9 bits specify the block offset.
- **ram256_t0_data [7:0]**: An 8-bit data input from Tag RAM 0, containing tag or validity information for a specific cache line. This input is used to determine whether the requested data is valid and matches the tag of the cache line.
- **ram256_t1_data [7:0]**: An 8-bit data signal from Tag RAM 1, containing tag or validity information for a different cache line. This input is used to determine whether the requested data is valid and matches the tag of the cache line.
- **ram512_d0_data [15:0]**: A 16-bit signal from Data RAM 0 representing the lower half of cached block data.
- **ram512_d1_data [15:0]**: A 16-bit signal from Data RAM 1 providing the upper half of cached block data.

### **Outputs**
- **io_mem_valid**: A 1-bit signal is asserted HIGH when a valid memory request is issued by the controller to fetch data during a cache miss.
- **io_mem_addr [16:0]**: A 17-bit signal specifying the external memory address for reading or writing data during memory transactions.
- **l1b_wait**: A 1-bit signal asserted to notify the L1 cache to pause new requests while the controller resolves a miss or fetches data.
- **l1b_data [31:0]**: A 32-bit output signal combining data from Data RAM 0 and Data RAM 1, adjusted for unaligned accesses if required.
- **ram256_t0_we**: A 1-bit write enable signal for Tag RAM 0, activated during cache updates to store new tags or validity bits.
- **ram256_t0_addr [7:0]**: An 8-bit address output for Tag RAM 0, specifying the location to access or modify a tag or validity bit.
- **ram256_t1_we**: A 1-bit write enable signal for Tag RAM 1, used to update tags or validity bits in another cache line.
- **ram256_t1_addr [7:0]**: An 8-bit address output for Tag RAM 1, specifying the address for tag or validity bit access or modification.
- **ram512_d0_we**: A 1-bit write enable signal for Data RAM 0, used to store the lower half of a cache line during updates.
- **ram512_d0_addr [8:0]**: A 9-bit address output for Data RAM 0, identifying the memory location for reading or writing the lower half of a cache line.
- **ram512_d1_we**: A 1-bit write enable signal for Data RAM 1, activated to store the upper half of a cache line.
- **ram512_d1_addr [8:0]**: A 9-bit address output for Data RAM 1, specifying the location for accessing or modifying the upper half of a cache line.

## Design Specifications
The cache controller manages fetching instruction data, ensuring that valid cached data is used whenever possible. If the requested data is not in the cache, it fetches it from memory and updates the cache.

### Cache Hit and Miss Behavior
- If the requested data is available in the cache, no memory read should occur.
- If the data is missing, the controller should initiate a memory fetch by asserting a valid memory request signal.

### State Transitions
- **Idle**: The controller waits for requests. If the requested data is missing, it initiates a memory fetch.
- **Read Memory Block 0**: Reads the first part of the instruction from memory.
- **Read Memory Block 1**: Reads the second part of the instruction from memory.
- **Read Cache**: Ensures the fetched data is valid and updates the cache if necessary.

### Memory Read Operations
- The memory request signal should only be active when a read operation is required.
- The memory address must always be within the allowed range.
- The controller should only transition between read states when the memory signals indicate readiness.

### Write Enable Control
- The write enable signal should only be active when updating cache memory.
- Data should only be written to cache during valid read operations.

### L1 Cache Wait Behavior
- The wait signal should be active when the cache does not have valid data.
- The wait signal should be cleared once data is available.

## Assertion Requirements
Develop SystemVerilog assertions to validate the following behaviors:

### 1. Reset Behavior
- When the reset signal is high, all internal states and control signals should be properly initialized.
- The cache controller should return to its idle state, disable write operations, and clear any pending memory requests.

### 2. Memory Address Validation
- Ensures that whenever a memory operation is initiated, the memory address remains within the valid 17-bit address range. 
- This check happens in the same cycle when a memory request is active, preventing out-of-bounds memory access.

### 3. Data RAM Address Validation
- Guarantees that when a write operation is enabled, the memory address falls within the expected 9-bit range. 
- This is checked immediately in the same cycle to prevent invalid memory writes.

### 4. Write Enable Timing Validation
- Enforces that the write enable signal is only active during memory read operations. 
- If it is asserted, the system must be in either the first or second memory read state within the next two cycles. This prevents accidental writes outside the designated states.

### 5. L1 Cache Wait Validation
- Ensures that if data is missing in the cache, the wait signal must be asserted in the next cycle. 
- This guarantees that the controller correctly signals a waiting state when required.

### 6. State Transition from IDLE
- Confirms that if the system is idle and the requested data is missing, it must move to the first memory read state. 
- This transition is checked in the same cycle to ensure immediate response to a cache miss.

### 7. State Transition from the First to the Second Memory Read State
- Ensures that when the system is fetching the first part of memory and memory becomes ready, it must move to the second read state in the next cycle.
-  This guarantees that the controller fetches data in a structured manner.

### 8. State Transition from the Second Memory Read State to Cache Read
- Validates that once the second memory read is completed, the controller must transition to the cache read state in the next cycle. 
- This ensures that the fetched data is correctly processed.

### 9. Write Enable Should Be Disabled in IDLE
- Ensures that no write operations occur while the system is in the idle state. 
- This is checked in the same cycle to prevent unnecessary writes when no memory operation is ongoing.

### 10. Memory Request Signal Should Be Low in IDLE
- Confirms that when the system is idle, it should not signal a memory operation. 
- This is checked immediately to ensure no unnecessary memory requests.

### 11. L1 Cache Wait Signal in Cache Read State
- Ensures that if the system is reading from the cache, the wait signal should only be active if the required data is still not available. 
- This is checked in the same cycle to avoid incorrect cache access behavior.

### 12. Memory Request Signal in the Second Memory Read State
- Enforces that when the system is fetching the second part of memory, the memory request signal must be high. 
- This ensures uninterrupted fetching and is checked in the same cycle.

### 13. Transition from IDLE when Data is Not Ready
- Ensures that if the system is idle but cache data is missing, it must move to the first memory read state in the next cycle. 
- This guarantees that missing data is fetched without unnecessary delay.


## Deliverables
Please provide SystemVerilog assertions that:
- Cover all the validation requirements listed above.
- Include clear error messages for easier debugging.
- Follow industry standards for verification efficiency.

Can you add SystemVerilog assertions to this RTL design to validate all specified behaviors? Please ensure assertions provide clear error messages for simulation failures and follow industry standards for concise, effective verification.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
