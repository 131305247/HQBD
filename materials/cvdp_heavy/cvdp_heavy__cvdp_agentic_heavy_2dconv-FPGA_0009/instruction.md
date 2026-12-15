You’ll find the Convolutor RTL in `/code/src/verilog/Modules/Convolutor/Convolutor.v`

The verification team has identified several functional mismatches in the 3×3 convolution engine:

* **Output framing & sign inversion**
  The top–level output bus is driven straight from the full-width accumulation register, so no intended bit-width slicing or MSB inversion occurs.

* **Image-buffer update omission**
  In “pixel-streaming” mode, the line buffer shifts its existing entries correctly but never latches the newest incoming triplet at the tail of the buffer.

* **Kernel-buffer update omission**
  In “coefficient-programming” mode, the coefficient shift register performs the shift but similarly fails to capture the new triplet at the end of its buffer.

* **Partial-sum overwrite instead of accumulate**
  The first partial-sum register is overwritten on each loop iteration rather than summing all four tapped products, so only the last product contributes.

* **Center-tap missing from final sum**
  The final accumulation step adds only the two 2×2 partial sums and omits the single center product, yielding a 2×2 convolution instead of the intended 3×3.

**Task:**
Review `Convolutor.v` and implement these corrections:

1. **Proper output slicing & inversion**
2. **Complete line-buffer loading for image and kernel data**
3. **True accumulation in the first summation stage**
4. **Include the center coefficient product in the final result**

**Deliverables:**  
Corrected RTL code with all functional fixes

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
