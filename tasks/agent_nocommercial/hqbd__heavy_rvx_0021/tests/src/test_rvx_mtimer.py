import cocotb
from cocotb.triggers import RisingEdge, Timer
from cocotb.clock import Clock
import random

# --------------------------------------------
# Helper Functions
# --------------------------------------------

async def write_reg(dut, addr, value):
    dut.rw_address.value = addr
    dut.write_data.value = value
    dut.write_strobe.value = 0b1111
    dut.write_request.value = 1
    await RisingEdge(dut.clock)
    dut.write_request.value = 0
    await RisingEdge(dut.clock)

async def read_reg(dut, addr):
    dut.rw_address.value = addr
    dut.read_request.value = 1
    await RisingEdge(dut.clock)
    dut.read_request.value = 0
    await RisingEdge(dut.clock)
    return int(dut.read_data.value)

# --------------------------------------------
# Individual Test Cases
# --------------------------------------------

@cocotb.test()
async def test_reset(dut):
    """Verify reset behavior"""
    cocotb.start_soon(Clock(dut.clock, 10, unit="ns").start())
    dut.reset.value = 1
    for _ in range(3):
        await RisingEdge(dut.clock)
    dut.reset.value = 0
    await RisingEdge(dut.clock)

    assert dut.read_response.value == 0
    assert dut.write_response.value == 0
    assert dut.irq.value == 0
    assert dut.read_data.value == 0
    dut._log.info(" Reset test passed.")


@cocotb.test()
async def test_cr_enable_disable(dut):
    """Test writing and reading CR.EN"""
    cocotb.start_soon(Clock(dut.clock, 10, unit="ns").start())
    dut.reset.value = 1
    await RisingEdge(dut.clock)
    dut.reset.value = 0

    for val in [0, 1]:
        await write_reg(dut, 0x00, val)
        read_val = await read_reg(dut, 0x00)
        dut._log.info(f"CR.EN write={val}, read={read_val}")
        assert read_val == val
    dut._log.info(" CR enable/disable test passed.")


@cocotb.test()
async def test_random_cr_values(dut):
    """Random CR.EN values"""
    cocotb.start_soon(Clock(dut.clock, 10, unit="ns").start())
    dut.reset.value = 1
    await RisingEdge(dut.clock)
    dut.reset.value = 0

    for i in range(5):
        val = random.randint(0, 1)
        await write_reg(dut, 0x00, val)
        read_val = await read_reg(dut, 0x00)
        dut._log.info(f"Random[{i}] CR.EN write={val}, read={read_val}")
        assert read_val == val
    dut._log.info(" Random CR write/read test passed.")


@cocotb.test()
async def test_write_mtimecmp(dut):
    """Write and read MTIMECMP"""
    cocotb.start_soon(Clock(dut.clock, 10, unit="ns").start())
    dut.reset.value = 1
    await RisingEdge(dut.clock)
    dut.reset.value = 0

    lo_val, hi_val = 0x55667788, 0x99AABBCC
    await write_reg(dut, 0x0C, lo_val)
    await write_reg(dut, 0x10, hi_val)
    lo_read = await read_reg(dut, 0x0C)
    hi_read = await read_reg(dut, 0x10)

    dut._log.info(f"MTIMECMP lo: 0x{int(lo_read):x}, hi: 0x{int(hi_read):x}")
    assert lo_read == lo_val
    assert hi_read == hi_val
    dut._log.info(" MTIMECMP read/write test passed.")


@cocotb.test()
async def test_timer_increment(dut):
    """Check mtime increments"""
    cocotb.start_soon(Clock(dut.clock, 10, unit="ns").start())
    dut.reset.value = 1
    await RisingEdge(dut.clock)
    dut.reset.value = 0

    await write_reg(dut, 0x00, 1)
    await Timer(100, unit="ns")
    mtime_lo = await read_reg(dut, 0x04)
    dut._log.info(f"MTIMEL = 0x{int(mtime_lo):x}")
    assert mtime_lo > 0
    dut._log.info(" MTIME increment test passed.")


@cocotb.test()
async def test_irq_trigger(dut):
    """IRQ triggers when mtime >= mtimecmp"""
    cocotb.start_soon(Clock(dut.clock, 10, unit="ns").start())
    dut.reset.value = 1
    await RisingEdge(dut.clock)
    dut.reset.value = 0

    await write_reg(dut, 0x00, 0)
    await write_reg(dut, 0x04, 0)
    await write_reg(dut, 0x08, 0)
    await write_reg(dut, 0x0C, 5)
    await write_reg(dut, 0x10, 0)
    await write_reg(dut, 0x00, 1)

    for i in range(20):
        await RisingEdge(dut.clock)
        if dut.irq.value == 1:
            dut._log.info(f"IRQ triggered at cycle {i}")
            break

    assert dut.irq.value == 1
    dut._log.info(" IRQ trigger test passed.")

@cocotb.test()
async def test_mtimecmp_boundary_values(dut):
    """Test min and max values in mtimecmp"""
    cocotb.start_soon(Clock(dut.clock, 10, unit="ns").start())
    dut.reset.value = 1
    await RisingEdge(dut.clock)
    dut.reset.value = 0

    for val in [0x00000000, 0xFFFFFFFF]:
        await write_reg(dut, 0x0C, val)
        await write_reg(dut, 0x10, val)
        lo = await read_reg(dut, 0x0C)
        hi = await read_reg(dut, 0x10)
        assert lo == val, f"MTIMECMPL mismatch at 0x{int(val):x}"
        assert hi == val, f"MTIMECMPH mismatch at 0x{int(val):x}"
@cocotb.test()
async def test_timer_disabled_no_increment(dut):
    """Timer should not increment if CR.EN is 0"""
    cocotb.start_soon(Clock(dut.clock, 10, unit="ns").start())
    dut.reset.value = 1
    await RisingEdge(dut.clock)
    dut.reset.value = 0

    await write_reg(dut, 0x00, 0)  # Disable
    await Timer(100, unit="ns")
    lo = await read_reg(dut, 0x04)
    hi = await read_reg(dut, 0x08)
    assert lo == 0 and hi == 0, "MTIME incremented with CR.EN = 0"
@cocotb.test()
async def test_write_partial_strobe_ignored(dut):
    """Write with partial strobe should be ignored (write_word check fails)"""
    cocotb.start_soon(Clock(dut.clock, 10, unit="ns").start())
    dut.reset.value = 1
    await RisingEdge(dut.clock)
    dut.reset.value = 0

    # Try writing with only lowest byte enabled
    dut.rw_address.value = 0x00
    dut.write_data.value = 0xFFFFFFFF
    dut.write_strobe.value = 0b0001
    dut.write_request.value = 1
    await RisingEdge(dut.clock)
    dut.write_request.value = 0
    await RisingEdge(dut.clock)

    val = await read_reg(dut, 0x00)
    assert val == 0, "Partial write should not be accepted"
@cocotb.test()
async def test_unaligned_address_no_effect(dut):
    """Write to unaligned address should not affect internal state"""
    cocotb.start_soon(Clock(dut.clock, 10, unit="ns").start())
    dut.reset.value = 1
    await RisingEdge(dut.clock)
    dut.reset.value = 0

    # Write to misaligned address (e.g., 0x03)
    dut.rw_address.value = 0x03
    dut.write_data.value = 0xDEADBEEF
    dut.write_strobe.value = 0b1111
    dut.write_request.value = 1
    await RisingEdge(dut.clock)
    dut.write_request.value = 0
    await RisingEdge(dut.clock)

    # Write to aligned CR to check no corruption occurred
    await write_reg(dut, 0x00, 1)
    assert await read_reg(dut, 0x00) == 1, "Unaligned access corrupted register map"

@cocotb.test()
async def test_cr_enable_toggle_loop(dut):
    """Toggle CR.EN using loop and verify state"""
    cocotb.start_soon(Clock(dut.clock, 10, unit="ns").start())
    dut.reset.value = 1
    await RisingEdge(dut.clock)
    dut.reset.value = 0

    for i in range(10):
        val = i % 2  # alternate between 0 and 1
        await write_reg(dut, 0x00, val)
        read_val = await read_reg(dut, 0x00)
        dut._log.info(f"[{i}] CR.EN write={val}, read={read_val}")
        assert read_val == val, f"Mismatch at iteration {i}"
@cocotb.test()
async def test_mtimecmp_looped_values(dut):
    """Write a series of increasing values to mtimecmp"""
    cocotb.start_soon(Clock(dut.clock, 10, unit="ns").start())
    dut.reset.value = 1
    await RisingEdge(dut.clock)
    dut.reset.value = 0

    for i in range(5):
        lo_val = i * 0x11111111
        hi_val = i * 0x01010101
        await write_reg(dut, 0x0C, lo_val)
        await write_reg(dut, 0x10, hi_val)

        lo_read = await read_reg(dut, 0x0C)
        hi_read = await read_reg(dut, 0x10)

        dut._log.info(f"[{i}] MTIMECMPL=0x{int(lo_read):x}, MTIMECMPH=0x{int(hi_read):x}")
        assert lo_read == lo_val
        assert hi_read == hi_val
@cocotb.test()
async def test_cr_toggle_multiple_times(dut):
    """Rapid CR.EN toggling via loop"""
    cocotb.start_soon(Clock(dut.clock, 10, unit="ns").start())
    dut.reset.value = 1
    await RisingEdge(dut.clock)
    dut.reset.value = 0

    for i in range(20):
        val = i % 2
        await write_reg(dut, 0x00, val)
        actual = await read_reg(dut, 0x00)
        assert actual == val, f"CR.EN mismatch at toggle {i}"
@cocotb.test()
async def test_reset_during_operation(dut):
    """Trigger reset in the middle of CR and MTIME operations"""
    cocotb.start_soon(Clock(dut.clock, 10, unit="ns").start())
    dut.reset.value = 1
    await RisingEdge(dut.clock)
    dut.reset.value = 0

    await write_reg(dut, 0x00, 1)  # enable timer
    await Timer(100, unit="ns")

    dut.reset.value = 1
    await RisingEdge(dut.clock)
    dut.reset.value = 0

    val = await read_reg(dut, 0x00)
    assert val == 0, "CR.EN not cleared on reset"
    assert dut.irq.value == 0, "IRQ not cleared on reset"
@cocotb.test()
async def test_cr_enable_then_disable_loop_timing(dut):
    """Enable timer briefly in a loop and check MTIME progress"""
    cocotb.start_soon(Clock(dut.clock, 10, unit="ns").start())
    dut.reset.value = 1
    await RisingEdge(dut.clock)
    dut.reset.value = 0

    increments = []
    for i in range(5):
        await write_reg(dut, 0x00, 1)
        await Timer(50, unit="ns")
        await write_reg(dut, 0x00, 0)
        mtime = await read_reg(dut, 0x04)
        increments.append(mtime)
        await Timer(50, unit="ns")

    for i in range(1, len(increments)):
        assert increments[i] > increments[i - 1], f"MTIME did not grow at step {i}"
@cocotb.test()
async def test_mtimecmp_no_change_on_redundant_write(dut):
    """Write same value repeatedly to MTIMECMP and ensure no side effect"""
    cocotb.start_soon(Clock(dut.clock, 10, unit="ns").start())
    dut.reset.value = 1
    await RisingEdge(dut.clock)
    dut.reset.value = 0

    cmp_lo = 0x00000010
    cmp_hi = 0x00000000

    for _ in range(5):
        await write_reg(dut, 0x0C, cmp_lo)
        await write_reg(dut, 0x10, cmp_hi)

    lo = await read_reg(dut, 0x0C)
    hi = await read_reg(dut, 0x10)
    assert lo == cmp_lo and hi == cmp_hi, "Redundant MTIMECMP write changed value"
@cocotb.test()
async def test_irq_edge_trigger_only_once(dut):
    """Ensure IRQ only asserts once and remains stable"""
    cocotb.start_soon(Clock(dut.clock, 10, unit="ns").start())
    dut.reset.value = 1
    await RisingEdge(dut.clock)
    dut.reset.value = 0

    await write_reg(dut, 0x00, 0)
    await write_reg(dut, 0x04, 0)
    await write_reg(dut, 0x08, 0)
    await write_reg(dut, 0x0C, 10)
    await write_reg(dut, 0x10, 0)
    await write_reg(dut, 0x00, 1)

    irq_seen = False
    for _ in range(20):
        await RisingEdge(dut.clock)
        if dut.irq.value == 1:
            irq_seen = True
            break
    assert irq_seen, "IRQ not asserted"

    # Check that it stays asserted
    for _ in range(10):
        await RisingEdge(dut.clock)
        assert dut.irq.value == 1, "IRQ de-asserted unexpectedly"
@cocotb.test()
async def test_toggle_cmp_during_counting(dut):
    """While timer is running, adjust mtimecmp to test delayed IRQ"""
    cocotb.start_soon(Clock(dut.clock, 10, unit="ns").start())
    dut.reset.value = 1
    await RisingEdge(dut.clock)
    dut.reset.value = 0

    await write_reg(dut, 0x0C, 50)
    await write_reg(dut, 0x10, 0)
    await write_reg(dut, 0x00, 1)

    for i in range(100):
        await RisingEdge(dut.clock)
        if i == 25:
            await write_reg(dut, 0x0C, 80)  # delay IRQ
        if i == 60:
            await write_reg(dut, 0x0C, 10)  # make IRQ condition true
        if dut.irq.value == 1:
            break
    assert dut.irq.value == 1
@cocotb.test()
async def test_irq_clear_after_reset_loop(dut):
    """Trigger IRQ, then reset multiple times and verify it clears each time"""
    cocotb.start_soon(Clock(dut.clock, 10, unit="ns").start())

    for i in range(3):
        dut.reset.value = 1
        for _ in range(2): await RisingEdge(dut.clock)
        dut.reset.value = 0
        await RisingEdge(dut.clock)

        await write_reg(dut, 0x04, 10)
        await write_reg(dut, 0x08, 0)
        await write_reg(dut, 0x0C, 5)
        await write_reg(dut, 0x10, 0)
        await write_reg(dut, 0x00, 1)

        for _ in range(5):
            await RisingEdge(dut.clock)
        assert dut.irq.value == 1

        # Reset should clear it
        dut.reset.value = 1
        await RisingEdge(dut.clock)
        dut.reset.value = 0
        await RisingEdge(dut.clock)
        assert dut.irq.value == 0, f"IRQ not cleared after reset in loop {i}"
