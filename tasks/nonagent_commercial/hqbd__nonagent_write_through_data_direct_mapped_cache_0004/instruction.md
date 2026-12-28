Modify the SystemVerilog testbench `tb_ddm_cache` to integrate the checker functionality to test the `ddm_cache` module. The testbench provided in the context already has a stimulus generator for many test cases. The purpose of the testbench checker is to verify the functionality of the Direct Data Mapped Cache against the given design specification.

## **Design Specification**:
The `ddm_cache` module implements a direct-mapped cache for CPU and memory operations. It supports cache reads and writes, uncached accesses, and memory read delays.

The `ddm_cache` module has the following interface:

## Interface:
###  Inputs:

- `clk(1-bit)`: Clock signal. The module operates on the rising edge of `clk`. It synchronizes the operations within the cache logic.

- `rst_n(1-bit)`: 1-bit asynchronous, active-low reset signal. This is triggered on a negedge (falling edge) of the reset signal. When rst_n is asserted (`rst_n` = 0), all the cache locations are invalidated

- `cpu_addr (32-bit,[31:0])`: A 32-bit input representing the memory address issued by the CPU for a read or write operation. This address is used by the cache to determine if a cache hit or miss occurs.

- `cpu_dout (32-bit,[31:0])`: A 32-bit input that carries data emitted by the CPU when writing to memory.

- `cpu_strobe(1-bit)`: A ACTIVE HIGH signal indicating that the CPU wants to perform a read or write operation.

- `cpu_rw:(1-bit)` A control signal indicating the type of operation to be performed by the CPU. cpu_rw = 1 represents a memory write operation, while cpu_rw = 0 represents a memory read operation.

- `uncached(1-bit)`: A control signal where uncached = 1 indicates that the operation is accessing an uncached I/O port (instead of memory). When uncached = 0, a regular memory operation is performed.

- `mem_dout(32-bit, [31:0])`: A 32-bit input that carries data from memory. This data is provided to the cache when there is a cache miss and is forwarded to the CPU if it is a read operation.

- `mem_ready(1-bit)`: A signal indicating that memory is ready with the data to be provided to the cache

### Outputs:

- `cpu_din (32-bit, [31:0])`: A 32-bit output that carries data to the CPU during a read operation. This can either be data from the cache or from memory in the event of a cache miss.

- `mem_din(32-bit, [31:0])`: A 32-bit output carrying data from the CPU to memory when via cache during a write operation

- `cpu_ready(1-bit)`: A signal indication from the cache that data is ready for the CPU to be read.

- `mem_strobe(1-bit)`: A signal that indicates that the memory is going to be accessed by the cache for a read or write operation

- `mem_rw`: The read/write control signal for memory. It reflects the cpu_rw signal, indicating whether the operation is a read (0) or write (1) to memory.

- `mem_addr(32-bit ,[31:0])`: A 32-bit output representing the memory address sent to the memory during the read/write operation from the cache.

- `cache_hit(1-bit)` - A ACTIVE HIGH signal indicating memory location is available in Cache.

- `cache_miss(1-bit)` - A ACTIVE HIGH signal indicating memory location is not available in Cache.

- `d_data_out(32-bit,[31:0])` - Data at a particular index(location) of the cache.

## Module Functionality:
- Asynchronous Reset: When `rst_n` is asserted (`rst_n = 0`), all cache locations are invalidated .This ensures the cache is reset to a known state.

- Cache Operation: On each rising edge of `clk`, the cache processes the incoming requests from the CPU:

- Cache Read: If the CPU issues a read request and the address is present in the cache (`cache hit`), the corresponding data is returned to the CPU without accessing memory.

- Cache Miss: If the CPU accesses a memory address that is not cached (`cache miss`), the cache issues a memory read request to the memory. Once the data is retrieved from memory, it is stored in the cache for future accesses.

- Cache Write: If the CPU writes data, the cache writes the data into the cache entry corresponding to the address. If the operation is not cached (i.e., `uncached = 1`), the data is written directly to memory instead of the cache.

- Cache Management: Each cache entry has a valid bit, a tag, and data. The tag is used to determine whether a cache entry matches the requested address, and the valid bit indicates whether the entry contains valid data. When a write operation occurs, the corresponding cache entry is updated with the new tag and data.

- Memory Read/Write: If a cache miss occurs, the module performs a memory read operation (if `cpu_rw = 0`), waits for the memory to become ready (`mem_ready`), and then forwards the data to the CPU. Similarly, for write operations (`cpu_rw = 1`), the data is written to memory after it is cached.

- Cache Write Signal: The cache write signal (`cache_write`) is asserted when a write operation occurs, either because the CPU is performing a write or because the cache is updating its contents after a cache miss.

## **Edge Cases and Stress Testing** :
- Handle edge cases such as boundary address tests, memory delays, multiple write operations followed by reads, and cache invalidation scenarios.
- Stress test the cache with random address access and data input patterns.

## **Checker Requirements**:

**1. **Validation Logic****
    - Implement tasks that compare the actual output against expected results. 
    - Each task performs the required comparison after a delay of 10-time units once invoked.
    - Display results (pass/fail) for each test case. Provide success messages when expected and actual outputs match, and error messages when they don't.
    - End the simulation after all test cases are completed.
    
 **Validation Checkers** :

 -  `check_cache_read_miss`
      Verifies that the correct data is fetched from memory during a cache read miss.
      Checking operation : (`cpu_din == mem_dout`)

 -  `check_cache_write`
     Ensures that the data is correctly written to the cache during a write operation.
     Checking operation : (`d_data_dout == cpu_dout`)

-  `check_cache_read_hit`
    Confirm that the data read from the cache matches the expected value during a cache read hit.
    Checking operation : (`cpu_din == d_data_dout`)

-  `check_cache_write_after_reset`
    Check if the data is correctly written to the cache after a reset.
    Checking operation : (`d_data_dout == cpu_dout`)

-  `check_multiple_writes_read`
    Validates that the correct data is read from the cache after multiple write operations to the same address
    Checking operation :  (`d_data_dout == cpu_dout`)
 
-  `check_cache_miss_with_delays`
    Verifies that the correct data is fetched from memory after a cache miss and a delay in memory readiness
    Checking operation : (`cpu_din == mem_dout`)

-  `check_uncached_io_access`
    Ensures that uncached accesses are properly handled and data passes directly to the memory.
    Checking operations : (`uncached == 1`) , (`mem_din == cpu_dout`)

-  `check_random_access`
    Ensures the data read from the random address does not match with data written to a random address
    Checking operation : (`d_data_dout != cpu_dout`)

-  `check_cache_invalidation`
    Ensures that data is correctly fetched from memory after a cache invalidation.
    Checking operation : (`cpu_din == mem_dout`)

-  `check_boundary_address`
    Validates correct data handling when accessing boundary addresses in memory.
    Checking operation : (`d_data_dout == cpu_dout`) 
    Lower Boundary Address Used: `32'h00000000`
    Upper Boundary Address Used: `32'hFFFFFFFC`

-  `check_multiple_cache_hits_misses`
    Verifies that multiple cache hits and misses are correctly handled in sequence.
    Checking operations : (`cache_hit` && `cpu_din == d_data_dout`), (`!cache_hit` && `cpu_din == mem_dout`)
     
-  `check_cache_miss_and_delayed_memory_ready`
    Check if the correct data is fetched after a cache miss and a delayed memory ready signal.
    Checking operation : `cpu_din == mem_dout`

## Deliverables:
Provide a complete SystemVerilog testbench implementation that meets the above requirements and verifies the functionality of the `ddm_cache` module.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
