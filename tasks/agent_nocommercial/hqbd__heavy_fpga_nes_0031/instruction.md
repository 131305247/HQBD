The verification team has identified **functional inconsistencies** in the `ppu_ri` module, which is responsible for interfacing the NES CPU with internal PPU state via memory-mapped registers such as control, status, scroll, and VRAM I/O ports.

While address decoding and signal routing appear to function, the module exhibits several incorrect behaviors during simulation:

* The **display control register (0x2001) does not properly set output signals** such as `spr_en_out` and `bg_en_out`. When valid data is written with appropriate enable and chip select signals, these outputs remain low, indicating incorrect register latching or decode logic.

* The **scroll register (0x2005) fails to latch horizontal and vertical fine/coarse scroll values correctly**. Despite two consecutive writes with differing data, the `fh_out` and `ht_out` signals do not update as expected, breaking expected background movement and alignment.

* The **VRAM and palette write control via address decoding (0x2007) fails to assert write signals correctly**. Specifically, when the high byte of `vram_a_in` matches `0x3F`, the `pram_wr_out` signal should be asserted, but remains low, indicating either an address comparison failure or write logic bug.

* The **control register (0x2000) does not correctly update critical control fields** such as `nvbl_en_out`, `spr_pt_sel_out`, and name table select signals (`h_out`, `v_out`). These remain at default values even after valid writes, indicating either byte select or latch logic issues.

* The **pattern table select and increment amount fields fail to reflect written values**, resulting in incorrect tile fetch addresses and faulty scroll behavior during rendering.

**You'll find**  
* The `ppu_ri` module contains the RTL implementation of this.
* The more detailed document regarding this module can be found in: `ppu_ri_documentation.md`

Provide appropriate fix to the required module to ensure proper behavior.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
