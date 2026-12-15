You are a language model that has the following file operations available at your disposal:
  - **List files in a directory** by running one of the following commands: 
    - `ls`
    - `tree`
  - **Read files** by using:
    - `cat <filename>`
  - **Write files** by using:
    - `echo <content> > <filename>`
  - **Compile Verilog** by using `iverilog` such as:
    - `iverilog -o <output_filename>.out -g2012 <verilog_code_file> <verilog_testbench_file>`
  - **Run Simulation** by using:
    - `vvp <output_filename>.out`
  - **Update the file content** by using:
    - `sed -i '3s/old/new/' file.txt`
  - **Find current working directory** by using:
    - `pwd`

  You will be given a prompt and your task is to understand it and solve the given issue by using the commands mentioned above as needed. In the final step, you should create a Linux patch highlighting the necessary file updates to achieve the targeted goal.

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take)
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

I have a `direct_map_cache` module in the RTL directory. Write a SystemVerilog testbench named `tb_direct_map_cache.sv` in the verif directory that generates a wide range of read and write operations across different modes, such as compare and non-compare, and conditionally, like forced misses. 

## Module Instance

- Instantiate the `direct_map_cache` module as `uut` (Unit Under Test) in the testbench.

## Tasks 

Implement separate reusable tasks, each responsible for a specific stimulus scenario or operational mode in the cache. The tasks should cover at least the following functional areas:

### Initialization and Reset
- Prepares the environment by driving reset signals and ensuring the design is in a known state prior to applying any other inputs.

### Write with Compare Disabled
- Drives signals to perform write operations where compare logic is bypassed.
- Writes random or iterated data into cache lines to populate entries.

### Read with Compare Enabled
- Exercises a read operation that checks the tag field.

### Write with Compare Enabled
- Overwrites data in cache lines if a matching tag is detected, while compare is active.

### Read with Compare Disabled
- Retrieves data in a simpler access mode without relying on tag matching.

### Miss Scenario Generation
- Forces mismatches by selecting indices and tags unlikely to match existing entries.

### Offset Error Injection
- Applies an offset pattern that should trigger an error (e.g., least significant bit set in an address where it must remain clear).

### Coverage Corner Cases
- Specifically vary conditions that test partial hits, valid bit clearing, different dirty states, and scenarios where tags match but the valid bit is not set, or vice versa.
- Generate test sequence hits corner conditions such as:
  - A valid line with a matching tag.
  - A valid line with a mismatching tag.
  - An invalid line with a matching tag.
  - An invalid line with a mismatching tag.

Each task should display the relevant signals (e.g., indices, offsets, tags, data, and status flags) and outcomes (hit/miss, error indication) for traceability. The combination of these tasks must collectively cover the full range of operational behaviors.

## Test Scenarios & Structured Logging

- Use a systematic or random sequence that calls the above tasks multiple times with varying index, tag, and data values to ensure broad coverage.

- After each operation, print diagnostic messages that show the inputs and outputs, focusing on:
   - The action taken (read/write, compare mode or not).
   - The cache line/index/offset accessed.
   - Whether the operation resulted in a hit, miss, dirty line, or error.

## Test Execution Control

- Trigger the reset sequence to initialize the device under test.
- Call each stimulus task in an order that logically tests standard usage, corner cases, and error paths.
- Use repeat loops or nested loops (or a combination of both) to systematically cover different indices, tags, offsets, and data patterns.
- Finish the simulation using `$finish` when all tests are complete.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
