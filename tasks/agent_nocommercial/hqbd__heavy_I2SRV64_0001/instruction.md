The verification team has discovered that our `DCache_Arbiter.v` module is failing several basic scenarios during simulation. Although both read and write request signals toggle correctly, none of the arbiter outputs or internal handshaking signals behave as expected, preventing any downstream cache transactions from completing.

Specifically, the following critical failures were observed when running the provided Verilog TB (`tb_DCache_Arbiter.v`) with its four mini‐tests:

**1. Immediate write after reset fails to grant the write request**:

In Test 1 (`test_immediate_write_after_reset`), the TB drives a write immediately after deasserting reset with `Resp_Ready = 1`.

**Expected behavior (bug-free)**:
On the next clock,
  - `DCache_Req_Valid = 1`
  - `DCache_Req_Type = 1 (write)`
  - `DCache_Req_Paddr = 0x00123456789ABC`
  - `DCache_Req_Wrdata = 0xFEEDFACECAFED00D`
  - `DCache_Req_DataType = 3’b101`

Internally: `arbiter_busy = 1`, `req_pending = 2’b10`.

After one more clock, when the TB asserts `DCache_Resp_Done = 1`,
   - `DCache_WrResp_Ready = 1`
   - `DCache_WrResp_Done = 1` (for exactly one cycle).

**Observed failure (buggy RTL)**:
  - `DCache_Req_Valid = 0` (never asserts)
  - `DCache_Req_Type = 0` (reads instead of writes)
  - `DCache_Req_Paddr = 0x00000000000000` (wrong)
  - `DCache_Req_Wrdata = 0x00000000FFFFAAAA` (constant)
  - `arbiter_busy = 0`.

**2. Immediate read after reset does not grant the read request**

In Test 2 (`test_immediate_read_after_reset`), the TB drives a read immediately after reset with `Resp_Ready = 1`.

**Expected behavior (bug-free)**:

On the next clock,
  - `DCache_Req_Valid = 1`
  - `DCache_Req_Type = 0` (read)
  - `DCache_Req_Paddr = 0x00A5A5A5A5A5A5`
  - `DCache_Req_DataType = 3’b010`

Internally: `arbiter_busy = 1`, `req_pending = 2’b01`.

One clock later, when the TB asserts `DCache_Resp_Done = 1`,
  - `DCache_RdResp_Ready = 1`
  - `DCache_RdResp_Data = 0xDEADBEEFCAFEBABE`
  - `DCache_RdResp_Done = 1` (for exactly one cycle).

**Observed failure (buggy RTL)**:
   - `DCache_Req_Valid = 0` (never asserts)
   - `DCache_Req_Type = 1` (wrong direction)
   - `DCache_Req_Paddr = 0x00123456789ABC` (left over from prior write)
   - `arbiter_busy = 0`


**3. Simultaneous read + write after reset always appears idle**
In Test 3 (`test_simultaneous_rw_after_reset`), both `DCache_RdReq_Valid` and `DCache_WrReq_Valid` are asserted High at the same time (with `last_valid = 0`), so the write should win.

**Expected behavior (bug-free)**:
On the next clock,
 - `DCache_Req_Valid = 1`
 - `DCache_Req_Type = 1` (write)
 - `DCache_Req_Paddr = 0x00222222222222`

**Observed failure (buggy RTL)**:
 - `DCache_Req_Valid = 0` (never asserts) even though `Req_Type = 1`  and `Req_Paddr` are correct.

**4. Abort a read before it completes does not clear the pending read**
In Test 4 (`test_abort_read`), the TB drives a read (`DCache_RdReq_Valid = 1`, `DCache_RdReq_Paddr = 0x00333333333333`, `DCache_RdReq_DataType = 3’b010`) with `DCache_Resp_Ready = 1`, then one cycle later asserts `DCache_RdReq_Abort = 1` 

**Expected behavior (bug-free)**:
On the first clock after the read request,
 - `DCache_Req_Valid = 1`
 - `DCache_Req_Type = 0` (read)
 - `DCache_Req_Paddr = 0x00333333333333`

**Observed failure (buggy RTL)**:
On the first clock after the read request,
- `DCache_Req_Valid = 1`
- `DCache_Req_Type = 0`
- `DCache_Req_Paddr = 0x00222222222222` (wrong: old write address rather than 0x00333333333333)

These failures trace back to the following bugs in the existing RTL (`/code/Hardware_Source_Files/rtl/Core/DCache/DCache_Arbiter.v`)

The testbench (`tb_DCache_Arbiter.v` ) is at `/code/Hardware_Source_Files/rtl/verif/tb_DCache_Arbiter.v` and can be used as a reference.

**Your task**:
- Locate the buggy RTL at   `/code/Hardware_Source_Files/rtl/Core/DCache/DCache_Arbiter.v`
- Fix the RTL so that all the bugs mentioned for the above four cases get resolved.
- Place the corrected `DCache_Arbiter.v` in `/code/Hardware_Source_Files/rtl/Core/DCache/`, overwriting the buggy file.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
