I have a module `cr_ahbl_if.sv` located in the `/code/E902_RTL_FACTORY/gen_rtl/biu/rtl` directory. Please modify the module by adding SystemVerilog Assertions (SVA) to verify its AHB-Lite master interface and CPU handshake logic. The assertions should check the following conditions:

**1. hburst_zero_assertion:**
Verifies that the AHB burst control (`ahbLif_ahbl_hburst`) is always driven as a single-beat transfer (`3’b000`).

**2. htrans_lsb_zero_assertion:**
Ensures the least significant bit of the transfer type (`ahbLif_ahbl_htrans[0]`) is never asserted (always `0`).

**3. hsize_msb_zero_assertion:**
Confirms that the MSB of the transfer size field (`ahbLif_ahbl_hsize[2]`) remains 0, as only the lower two bits encode the actual size.

**4. hprot_matches_cpu_assertion:**
Checks that the AHB protection signals (`ahbLif_ahbl_hprot`) exactly mirror the CPU’s protection request(`cpu_prot`).

**5. cpu_sec_zero_assertion:**
Guarantees the “secure” flag on the CPU interface (`cpu_sec`) is permanently 0 (no secure transfers).

**6. rdata_echo_assertion:**
Validates that the data returned to the CPU (`cpu_rdata`) exactly matches the AHB read data bus (HRDATA).

**7. hwrite_matches_cpu_assertion:**
Asserts that the AHB write-enable signal (`ahbLif_ahbl_hwrite`) always equals the CPU’s write request(`cpu_write`).

**8. busy_inverse_idle_assertion:**
Ensures that the “busy” indicator(`ahblif_busy`) is always the logical inverse of the “idle” indicator(`ahblif_idle`).

**9. wdata_sel_bit_assertion:**
Confirms that the write-data select flag (`cpu_wdata_sel`) is a clean single-bit value (never X or Z).

**10. acc_err_bit_assertion:**
Verifies the access-error flag (`cpu_acc_err`) is always a defined single bit (0 or 1).

**11. bus_sec_zero_assertion:**
Ensures the bus security indicator (`ahbl_ahbLif_hsec`) is permanently 0, matching the non-secure policy.

**12. vec_redirect_matches_assertion:**
Checks that the AHB vector-redirect signal(`ahbLif_ahbl_vec_redrct`) exactly follows the CPU’s CPU_VEC_REDIRECT(`cpu_vec_redirect`) input.

If any of these conditions are violated during simulation, an appropriate error message should be displayed.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
