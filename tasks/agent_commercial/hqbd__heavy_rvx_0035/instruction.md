I have a module `rvx_spi.sv` located in the `/code/hardware/` directory. Please modify the module by adding SystemVerilog Assertions (SVA) to verify its SPI register, control interface, initialisation, and internal state machine. The assertions should check the following conditions:

**1. p\_reset\_read\_data:**
Verifies that after reset, `read_data` is set to `32'hdeadbeef`.

**2. p\_reset\_cpol:**
Checks that after reset, `cpol` is cleared to `0`.

**3. p\_reset\_cpha:**
Checks that after reset, `cpha` is cleared to `0`.

**4. p\_reset\_chip\_select:**
Confirms that after reset, `chip_select` is initialised to `8'hff`.

**5. p\_reset\_clock\_div:**
Ensures that after reset, `clock_div` is cleared to `0`.

**6. p\_reset\_state:**
Checks that after reset, `curr_state` is set to `SPI_READY`.

**7. p\_reset\_io:**
Verifies that after reset, `sclk` and `pico` are `0` and all chip select outputs (`cs`) are deasserted.

**8. p\_reset\_responses\_low:**
Ensures that after reset, both `write_response` and `read_response` are deasserted (`0`).

**9. p\_reset\_tx\_start\_low:**
Checks that after reset, `tx_start` is deasserted.

**10. p\_reset\_tx\_reg\_clear:**
Verifies that after reset, `tx_reg` is cleared to `8'h00`.

**11. p\_func\_write\_cpol:**
After a valid write to the CPOL register, checks that `cpol` updates to the written value.

**12. p\_func\_write\_cpha:**
After a valid write to the CPHA register, checks that `cpha` updates to the written value.

**13. p\_func\_write\_chip\_select:**
After a valid write to the CHIP_SELECT register, ensure that `chip_select` updates to the correct value.

**14. p\_func\_write\_clock\_conf:**
After a valid write to the CLOCK_CONF register, checks that `clock_div` is updated accordingly.

**15. p\_func\_write\_wdata\_ready:**
Verifies that a valid write to WDATA while in the READY or IDLE state loads the new value into `tx_reg`.

**16. p\_func\_cs\_idle:**
Checks that when `chip_select` is `8'hff`, the current state remains `SPI_READY`.

**17. p\_func\_read\_response:**
Ensures that whenever a read request occurs, the `read_response` is asserted on the next cycle.

**18. p\_func\_write\_response:**
Ensures that whenever a write request occurs, the `write_response` is asserted on the next cycle.

**19. p\_func\_tx\_start\_on\_write:**
Verifies that a valid write to WDATA in the READY or IDLE state sets `tx_start`.

**20. p\_func\_tx\_start\_clear\_on\_active:**
Checks that if `tx_start` is set and the SPI state is active (CPOL or CPOL\_N), `tx_start` is cleared on the next cycle.

**21. p\_func\_busy\_when\_active:**
Asserts that the SPI busy flag (`read_data[0]` for REG\_BUSY) is set whenever the SPI is in an active state (`SPI_CPOL` or `SPI_CPOL_N`).

**22. p\_func\_tx\_reg\_stable:**
Confirms that `tx_reg` only changes value when written or reset; otherwise, it remains stable.

**23. p\_func\_clock\_div\_stable:**
Confirms that `clock_div` only changes value when written or reset; otherwise, it remains stable.

**24. p\_func\_chip\_select\_stable:**
Confirms that `chip_select` only changes value when written or reset; otherwise, it remains stable.

**25. p\_func\_cpol\_stable:**
Confirms that `cpol` only changes value when written or reset; otherwise, it remains stable.

**26. p\_func\_cpha\_stable:**
Confirms that `cpha` only changes value when written or reset; otherwise, it remains stable.

**27. p\_func\_bitcount\_decrement:**
Verifies that `bit_count` decrements as expected on appropriate SPI state transitions.

If any of these conditions are violated during simulation, an appropriate error message should be displayed.

---

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
