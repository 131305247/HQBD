The verification team has reported that the current implementation of the EDMA engine contains issues related to how source and destination addresses are updated during transfers. Specifically, the datapath is incorrectly using the wrong portions of the `stride_reg` to increment `srcaddr` and `dstaddr`.

You’ll find:

- The top-level EDMA integration in `/code/src/edma.v`
- The datapath implementation in `/code/src/edma_dp.v`
- Supporting modules like `packet2emesh.v, emesh2packet.v` under `/code/src/`

Task:
- Review the `edma_dp.v` module and identify logic bugs affecting address computation.
- `srcaddr` should increment using the lower 16 bits of `stride_reg`.
- `dstaddr` should increment using the upper 16 bits of `stride_reg`.
- The current implementation mishandles sign extension, leading to incorrect memory accesses.

Could you look at the datapath RTL and identify a logic bug that causes a functional mismatch in the above scenarios?
Implement a fix to the RTL.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
