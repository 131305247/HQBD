A submodule verification was executed for `hash_func` module using the testbench located in `/code/hardware/tests/`, and the behavior was not as expected. 

The `hash_func` module performs a custom hash operation of eight steps:

- **Step 1**: It splits the 96-bit `key` into three 32-bit words (the 32-bit LSB are used for `a`, 32-bit MSB are used for `c` and the middle 32 bits are used for `b`) and initializes `a`, `b`, and `c` by adding each word to `32’hdeadbefb` fixed value and `initval` (with 32-bit wrap-around).

- All remaining steps follow the same template—pipeline the two “old” registers into their next versions, then update the third via $`dst = (dst ⊕ src) − { src[bp-1:0], src[31:bp] }`$ (wrapping to 32 bits), changing only dst, src, and the split index (bp):

  - **Step 2**: `dst=c1`, `src=b`, `bp=18`
  - **Step 3**: `dst=a2`, `src=c1`, `bp=21`
  - **Step 4**: `dst=b3`, `src=a2`, `bp=7`
  - **Step 5**: `dst=c4`, `src=b3`, `bp=16`
  - **Step 6**: `dst=a5`, `src=c4`, `bp=28`
  - **Step 7**: `dst=b6`, `src=a5`, `bp=18`
  - **Final**: `dst=hashed`, `src=b6`, `bp=8`. The XOR operation must be done between `c6` and `b6`, instead of `hashed` and `b6`.

Fix the required RTL files without changing the testbench files so that the tests that validate the `hash_func` module do not raise errors.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
