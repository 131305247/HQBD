The verification team has determined that our `cr_clint_regs.v` RTL is failing major functional and reset scenarios under simulation with the provided testbench (`tb_cr_clint_regs.v`). The module neither correctly resets nor updates MSIP and MTIMECMP registers, nor does it drive timer and interrupt outputs per the expected golden results.

When running `tb_cr_clint_regs.v` (at `/code/smart_run/logical/verif/tb_cr_clint_regs.v`), with the current buggy RTL in `/code/E902_RTL_FACTORY/gen_rtl/clint/rtl/cr_clint_regs.v`, the following behaviors are observed:


**1. Reset and Register Initialization Fails**
**Expected**:
- Upon assertion(LOW) and release(HIGH) of reset(`cpurst_b`), all outputs (`msip_value`, `mtimecmp_lo_value`, `mtimecmp_hi_value`, `clint_cpu_me_int`.) must be initialized to zero.

**Actual**:
- After assertion (LOW) and release(HIGH) of reset(`cpurst_b`), `msip_value` is incorrectly initialized to `1` .
- `mtimecmp_lo_value` is initialized to `0x00001111` .
- `clint_cpu_me_int` is stuck at zero.

**2. M-mode Write and Access Controls Broken**
**Expected**:
- Writes to `msip_en`, `mtimecmp_lo_value`, and `mtimecmp_hi_value` should succeed only in M-mode (`cpu_clint_mode == 2'b11`).
- Non-M-mode (`cpu_clint_mode` not equal to 2'b11) writes should be completely ignored and must set these values to 0.

**Actual**:
- Writes to MSIP and MTIMECMP registers are allowed in incorrect CPU modes due to faulty mode checking logic (`cpu_clint_mode` compared against 2'b10 instead of 2'b11).


**3. Register Readback and Output Path Errors**
**Expected**:
- After a successful register write in M-mode, the outputs `msip_value`, `mtimecmp_lo_value`, and `mtimecmp_hi_value` should update to reflect the values written by the testbench.
- The outputs `mtime_lo_value` and `mtime_hi_value` should always reflect the current value on the input `sysio_clint_mtime` (split into lower and upper 32 bits).
- Output signals `clint_cpu_me_int`, `clint_cpu_ms_int`, and `clint_cpu_mt_int` should update in real time to accurately reflect their respective register and timer states, based on the specification and the test stimulus.

**Actual**:
- The outputs (`msip_value`, `mtimecmp_lo_value`, `mtimecmp_hi_value`) do not reliably update after write operations; in several cases, they remain stuck at their initial (often incorrect) reset values, regardless of testbench writes.
- Timer outputs `mtime_lo_value` and `mtime_hi_value` are always fixed at hardcoded values (0x00001111 and 0x11110000) and do not reflect the dynamic value applied to sysio_clint_mtime.
- `clint_cpu_me_int` remains permanently stuck at zero, with no response to register writes or input changes.

**4. Timer Compare and Interrupt Generation Fails**
**Expected**:
- `clint_cpu_mt_int` should assert HIGH (1) precisely when the timer (`sysio_clint_mtime`) value meets or exceeds the combined compare value (`{mtimecmp_hi, mtimecmp_lo}`).
- Before the compare match, `clint_cpu_mt_int` should remain deasserted (0).

**Actual**:
- `clint_cpu_mt_int` does not assert to HIGH when the timer crosses or exceeds the compare value; it sometimes remains low regardless of timer or compare register updates.

**5. Register Clear and MSIP Behavior Broken**
**Expected**:
- Writing 0 to `MSIP` in M-mode should reliably clear the register, resulting in `msip_value equal` to 0 and `clint_cpu_ms_int` deasserted (0).

**Actual**:
- Clearing MSIP in M-mode has no effect; after the operation, `msip_value` remains at 1 and `clint_cpu_ms_int` is asserted HIGH.

**Your task**:

- Locate the buggy RTL at `/code/E902_RTL_FACTORY/gen_rtl/clint/rtl/cr_clint_regs.v`.
- Fix the RTL so that all the bugs outlined above are resolved.
- Place the corrected cr_clint_regs.v in `/code/E902_RTL_FACTORY/gen_rtl/clint/rtl`.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
