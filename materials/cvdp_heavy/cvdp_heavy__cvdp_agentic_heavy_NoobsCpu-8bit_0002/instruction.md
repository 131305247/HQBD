Create a top-level RTL module named **`noobs_cpu`** in `/code/vmodel/noobs_cpu.v` which integrates CPU sub-blocks..

This file defines the **top-level “NOOBS CPU” module** and integrates all lower-level blocks that already exist—unchanged—in the same directory:
| Path                                | Module inside | Role in the pipeline                                |
|-------------------------------------|---------------|-----------------------------------------------------|
| `/code/vmodel/ifetch.v`             | `ifetch`      | instruction fetch & program-counter control         |
| `/code/vmodel/idecode.v`            | `idecode`     | instruction decode & pipeline control               |
| `/code/vmodel/register_file.v`      | `reg_file`    | four 8-bit general-purpose registers                |
| `/code/vmodel/execute.v`            | `execute`     | ALU, branch, load/store & status register           |
| `/code/vmodel/asserts.v`            | *header only* | optional lightweight assertions – just `include` it |
| `/code/vmodel/noobs_cpu_defines.vh` | *header only* | global op-codes, widths, debug macros               |

---

## **1 Top-module interface**

```verilog
`timescale 1ns/1ps
`include "noobs_cpu_defines.vh"   // op-codes / widths / debug flags
`include "asserts.v"

module noobs_cpu (
    // clock & reset
    input           clk,
    input           reset_,

    // Instruction-memory (read-only)
    input  [7:0]    i_data,   // byte coming from IMEM
    output [11:0]   i_addr,   // fetch address to IMEM

    // Data-memory (read/write)
    input  [7:0]    m_rd_data,
    output [7:0]    m_wr_data,
    output [11:0]   m_addr,
    output          m_rd,
    output          m_wr,
    output          m_en
`ifdef SYNTHESIS_DEBUG
  , output [7:0]    REG0, REG1, REG2, REG3,
    output [7:0]    REG_WR_DATA,
    output [1:0]    REG_WR_SEL,
    output          REG_WR_EN
`endif
);
```

---

## **2 High-level behaviour**

1. **Four-stage pipeline**

   * *Fetch* pulls a byte from `i_data` each cycle and supplies an address on `i_addr`.
   * *Decode* interprets the byte, generates control and register indices, and enables subsequent stages.
   * *Register file* provides two read ports and one write port.
   * *Execute* performs the ALU/branch or memory operation and drives all data-memory signals (`m_*`).

2. **Clock & reset**

   * All sub-modules run from `clk`.
   * `reset_` is active-high and synchronous.

3. **Cycle counter (simulation-only)**
   If the macro `SYNTHESIS` is *not* defined, keep a 32-bit counter that increments every cycle and a 1-bit heartbeat `print_en`.
   Under `SYNTHESIS`, tie both to constant zero.

4. **Debug exports** (guarded by `SYNTHESIS_DEBUG`)

   * Expose the four architected registers.
   * Expose the write-back bus (`wr_data`, `wr_sel`, `wr_en`).

5. **Safety check**
   Declare a combinational flag.

   ```verilog
   wire data_memory_access_error = m_en & m_rd & m_wr;
   ```

   (Read and write may never be asserted together.)

---

## **3 Sub-module integration guidelines**

* **`u_ifetch`** (`ifetch.v`)
  – clock, reset, branch signal, target address, return address, fetch-enable, instruction byte in, instruction address out, pipeline-enable forward

* **`u_idecode`** (`idecode.v`)
  – clock, reset, instruction byte in, control outputs (exec control, register indices, immediate, branch target, pipeline enables, status & CR paths)

* **`u_reg_file`** (`register_file.v`)
  – clk, reset, two read ports from decode, one write port from execute, back-outputs four architectural registers

* **`u_execute`** (`execute.v`)
  – clk, reset, enable, ALU control, source operands from reg-file, immediate, status register in/out, data-memory master signals, branch feedback to `u_ifetch`, CR update

Wire names inside `noobs_cpu.v` are up to you; clarity over brevity.
The only strict rule: **top-level port list and widths may not change**.

---

## **4 Deliverable format**

Return *only* the complete Verilog source of `/code/vmodel/noobs_cpu.v`, ready to compile with

```sh
iverilog -g2012 noobs_cpu.v ifetch.v idecode.v register_file.v execute.v
```

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
