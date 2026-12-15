The verification team has discovered that our `cr_iahbl_top` module—which arbitrates between instruction and data busses and drives a single AHB-Lite master interface—is completely deadlocked. Although requests arrive correctly, no transfers ever complete: arbitration never grants, address/write operations are ignored, size and protection fields aren’t propagated, and read data never returns to the requester.

You’ll find:

- The top-level RTL in `/code/E902_RTL_FACTORY/gen_rtl/biu/rtl/cr_iahbl_top.v`.

- The instantiations verilog modules are found in the same folder as the top.

Identify and fix the bug in the `biu` module present in `/code/E902_RTL_FACTORY/gen_rtl/biu`

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
