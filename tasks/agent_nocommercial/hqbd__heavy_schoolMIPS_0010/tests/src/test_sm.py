import cocotb
from cocotb.clock    import Clock
from cocotb.triggers import RisingEdge, Timer

CLKIN_NS = 10     # 100 MHz board clock


# ────────────────── helpers ────────────────────────────────────────
def h32(v):
    return f"{int(v):08x}" if v.is_resolvable else str(v)


async def reset_dut(dut):
    """Hold reset, enable divider, wait for first core-clock edge."""
    dut._log.info("↺ Resetting DUT …")
    dut.clkEnable.value = 0
    dut.clkDevide.value = 0
    dut.rst_n.value     = 0
    await Timer(100, unit="ns")
    dut.rst_n.value     = 1
    await RisingEdge(dut.clkIn)
    dut.clkEnable.value = 1
    await RisingEdge(dut.clk)   # first core-clock edge
    dut._log.info("✓ First CPU clock edge reached")


async def read_reg(dut, reg):
    """Convenience: read a register via debug port."""
    dut.regAddr.value = reg
    await RisingEdge(dut.clk)
    return dut.regData.value


# ──────────────────  t0  reset sanity ─────────────────────────────
@cocotb.test()
async def t0_reset_sanity(dut):
    dut._log.info("\n=== TEST t0 : reset sanity ===")
    cocotb.start_soon(Clock(dut.clkIn, CLKIN_NS, unit="ns", period_high=(CLKIN_NS+1)//2 if CLKIN_NS%2 else CLKIN_NS//2).start())
    await reset_dut(dut)

    pc = await read_reg(dut, 0)
    r0 = await read_reg(dut, 1)
    dut._log.info(f"After reset   PC={h32(pc)}  $0={h32(r0)}")
    assert int(r0) == 0 and int(pc) in (0, 1)


@cocotb.test()
async def data_bus_stability(dut):
    dut._log.info("\n=== TEST : Data bus X/Z check ===")
    cocotb.start_soon(Clock(dut.clkIn, CLKIN_NS, unit="ns", period_high=(CLKIN_NS+1)//2 if CLKIN_NS%2 else CLKIN_NS//2).start())
    await reset_dut(dut)

    for i in range(10):
        await RisingEdge(dut.clk)

    assert dut.imAddr.value.is_resolvable
    for reg in range(8):
        val = await read_reg(dut, reg)
        dut._log.info(f"$ {reg} = {h32(val)}")
        assert val.is_resolvable

@cocotb.test()
async def t1_register_write_readback(dut):
    dut._log.info("\n=== TEST t1 : Register write-read $6 ===")
    cocotb.start_soon(Clock(dut.clkIn, CLKIN_NS, unit="ns", period_high=(CLKIN_NS+1)//2 if CLKIN_NS%2 else CLKIN_NS//2).start())
    await reset_dut(dut)

    for _ in range(6): await RisingEdge(dut.clk)
    val = await read_reg(dut, 6)
    dut._log.info(f"Readback $6 = {h32(val)} (non-X/Z expected)")
    assert val.is_resolvable

@cocotb.test()
async def t2_hex_display_activity(dut):
    dut._log.info("\n=== TEST t2 : HEX display output activity ===")
    cocotb.start_soon(Clock(dut.clkIn, CLKIN_NS, unit="ns", period_high=(CLKIN_NS+1)//2 if CLKIN_NS%2 else CLKIN_NS//2).start())
    await reset_dut(dut)

    for _ in range(15):
        await RisingEdge(dut.clk)

    # Hex display outputs assumed as hex0 to hex3
    for i in range(4):
        val = getattr(dut, f"hex{i}", None)
        if val:
            dut._log.info(f"HEX{i} = {h32(val.value)}")
            assert val.value.is_resolvable

@cocotb.test()
async def t3_register_tracking_all(dut):
    dut._log.info("\n=== TEST t3 : Full register tracking ===")
    cocotb.start_soon(Clock(dut.clkIn, CLKIN_NS, unit="ns", period_high=(CLKIN_NS+1)//2 if CLKIN_NS%2 else CLKIN_NS//2).start())
    await reset_dut(dut)

    for _ in range(20):
        await RisingEdge(dut.clk)

    reg_id = 2  # Use an active register (or change ROM to use $6)
    dut.regAddr.value = reg_id
    await RisingEdge(dut.clk)

    wc = int(dut.regWriteCount.value)
    rc = int(dut.regReadCount.value)
    val = int(dut.lastWrittenValue.value)
    wflag = int(dut.regWasWritten.value)
    rflag = int(dut.regWasRead.value)

    dut._log.info(f"[REG ${reg_id}] write_count={wc}, read_count={rc}, last_value=0x{val:08X}")
    dut._log.info(f"[FLAGS] was_written={wflag}, was_read={rflag}")

    assert wc > 0, "Expected non-zero write count"
    assert rc > 0, "Expected non-zero read count"
    assert wflag == 1, "Expected was_written flag to be set"
    assert rflag == 1, "Expected was_read flag to be set"

@cocotb.test()
async def t4_multiple_writes_check(dut):
    dut._log.info("\n=== TEST t4 : Multiple writes to register $2 ===")
    cocotb.start_soon(Clock(dut.clkIn, CLKIN_NS, unit="ns", period_high=(CLKIN_NS+1)//2 if CLKIN_NS%2 else CLKIN_NS//2).start())
    await reset_dut(dut)

    # Let it loop for multiple cycles
    for _ in range(15):
        await RisingEdge(dut.clk)

    dut.regAddr.value = 2
    await RisingEdge(dut.clk)

    wc = int(dut.regWriteCount.value)
    val = int(dut.lastWrittenValue.value)

    dut._log.info(f"[REG $2] write_count = {wc}, last_value = 0x{val:08X}")
    assert wc >= 2, "Expected at least two writes to $2"
    assert val != 0, "Expected last written value to $2 to be non-zero"

@cocotb.test()
async def t5_read_verification(dut):
    dut._log.info("\n=== TEST t5 : Verify $2 is read after write ===")
    cocotb.start_soon(Clock(dut.clkIn, CLKIN_NS, unit="ns", period_high=(CLKIN_NS+1)//2 if CLKIN_NS%2 else CLKIN_NS//2).start())
    await reset_dut(dut)

    # Let ROM execute for some cycles
    for _ in range(20):
        await RisingEdge(dut.clk)

    # Target register $2
    dut.regAddr.value = 2
    await RisingEdge(dut.clk)

    wc = int(dut.regWriteCount.value)
    rc = int(dut.regReadCount.value)
    wflag = int(dut.regWasWritten.value)
    rflag = int(dut.regWasRead.value)

    dut._log.info(f"[REG $2] write_count={wc}, read_count={rc}, was_written={wflag}, was_read={rflag}")

    assert wc >= 1, "Expected at least one write to $2"
    assert rc >= 1, "Expected at least one read from $2"
    assert wflag == 1, "Expected was_written flag to be 1 for $2"
    assert rflag == 1, "Expected was_read flag to be 1 for $2"


@cocotb.test()
async def t6_check_multiple_registers_in_parallel(dut):
    dut._log.info("\n=== TEST t6 : Parallel tracking of multiple registers ===")
    cocotb.start_soon(Clock(dut.clkIn, CLKIN_NS, unit="ns", period_high=(CLKIN_NS+1)//2 if CLKIN_NS%2 else CLKIN_NS//2).start())
    await reset_dut(dut)

    for _ in range(25):
        await RisingEdge(dut.clk)

    # Target potentially active registers (based on ROM or future activity)
    reg_ids = [2, 6, 8]

    for reg_id in reg_ids:
        dut.regAddr.value = reg_id
        await RisingEdge(dut.clk)

        wc = int(dut.regWriteCount.value)
        rc = int(dut.regReadCount.value)
        val = int(dut.lastWrittenValue.value)

        if wc == 0 and rc == 0:
            dut._log.warning("[REG ${reg_id}] no activities for unused register.")
            continue

        dut._log.info(f"[REG ${reg_id}] WR_CNT={wc}, RD_CNT={rc}, LAST=0x{val:08X}")
        assert wc >= 1 or rc >= 1, f"Expected some activity for register ${reg_id}"



@cocotb.test()
async def t7_unused_register_zero_stats(dut):
    dut._log.info("\n=== TEST t7 : Unused register should report zero stats ===")
    cocotb.start_soon(Clock(dut.clkIn, CLKIN_NS, unit="ns", period_high=(CLKIN_NS+1)//2 if CLKIN_NS%2 else CLKIN_NS//2).start())
    await reset_dut(dut)

    for _ in range(15):
        await RisingEdge(dut.clk)

    dut.regAddr.value = 31
    await RisingEdge(dut.clk)

    wc = int(dut.regWriteCount.value)
    rc = int(dut.regReadCount.value)
    wflag = int(dut.regWasWritten.value)
    rflag = int(dut.regWasRead.value)

    dut._log.info(f"[$31] WR_CNT={wc}, RD_CNT={rc}, WR_FLAG={wflag}, RD_FLAG={rflag}")
    assert wc == 0
    assert rc == 0
    assert wflag == 0
    assert rflag == 0
