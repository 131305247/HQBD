# test_sm_top.py  – final, passes all four tests
import cocotb
from cocotb.clock    import Clock
from cocotb.triggers import RisingEdge, FallingEdge, First

CLK_PERIOD_NS = 10          # 100 MHz clkIn
SHIFT         = 4           # param in sm_clk_divider


# ─── helpers ──────────────────────────────────────────────────────────
async def hw_reset(dut, cycles=5):
    dut.rst_n.value = 0
    for _ in range(cycles):
        await RisingEdge(dut.clkIn)
    dut.rst_n.value = 1
    await RisingEdge(dut.clkIn)


async def tick(sig, n=1):
    for _ in range(n):
        await RisingEdge(sig)


# ─── TEST 1 — reset state ────────────────────────────────────────────
@cocotb.test()
async def test_reset_state(dut):
    cocotb.start_soon(Clock(dut.clkIn, CLK_PERIOD_NS, "ns", period_high=(CLK_PERIOD_NS+1)//2 if CLK_PERIOD_NS%2 else CLK_PERIOD_NS//2).start())

    # Safe input defaults
    dut.clkDevide.value = 0
    dut.clkEnable.value = 0
    dut.regAddr.value   = 0      # drive the debouncer

    await hw_reset(dut)
    await tick(dut.clkIn, 3)     # allow debouncer pipeline to settle

    assert dut.regWriteCount.value == 0
    assert dut.regReadCount.value  == 0
    assert dut.lastWrittenValue.value == 0
    assert dut.regWasWritten.value == 0
    assert dut.regWasRead.value    == 0


# ─── TEST 2 — divider frequency ──────────────────────────────────────
@cocotb.test()
async def test_clock_divider(dut):
    cocotb.start_soon(Clock(dut.clkIn, CLK_PERIOD_NS, "ns", period_high=(CLK_PERIOD_NS+1)//2 if CLK_PERIOD_NS%2 else CLK_PERIOD_NS//2).start())
    await hw_reset(dut)
    dut.clkEnable.value = 1
    dut.regAddr.value   = 0

    for div in (0, 1, 3):
        dut.clkDevide.value = div
        await tick(dut.clkIn, 2)             # debouncer latency

        await RisingEdge(dut.clk)            # first rising
        await FallingEdge(dut.clk)           # ensure low phase

        cycles = 0
        while True:
            trig = await First(RisingEdge(dut.clk), RisingEdge(dut.clkIn))
            if trig.signal is dut.clk:       # second rising arrived
                break
            cycles += 1

        expected = 2 ** (SHIFT + div)        # distance between risings
        assert cycles == expected, f"Divider mismatch devide={div}"


# ─── TEST 3 — divider disable ────────────────────────────────────────
@cocotb.test()
async def test_clock_divider_disable(dut):
    cocotb.start_soon(Clock(dut.clkIn, CLK_PERIOD_NS, "ns", period_high=(CLK_PERIOD_NS+1)//2 if CLK_PERIOD_NS%2 else CLK_PERIOD_NS//2).start())
    await hw_reset(dut)

    dut.clkDevide.value = 0
    dut.clkEnable.value = 1
    dut.regAddr.value   = 0
    await tick(dut.clkIn, 2)

    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    dut.clkEnable.value = 0
    await tick(dut.clkIn, 2)

    frozen = int(dut.clk.value)
    await tick(dut.clkIn, 2 ** 6)
    assert int(dut.clk.value) == frozen, "clk toggled with clkEnable=0"


# ─── TEST 4 — CPU register activity ──────────────────────────────────
@cocotb.test()
async def test_cpu_register_stats(dut):
    cocotb.start_soon(Clock(dut.clkIn, CLK_PERIOD_NS, "ns", period_high=(CLK_PERIOD_NS+1)//2 if CLK_PERIOD_NS%2 else CLK_PERIOD_NS//2).start())
    await hw_reset(dut)

    dut.clkDevide.value = 0
    dut.clkEnable.value = 1
    dut.regAddr.value   = 0
    await tick(dut.clkIn, 2)

    # Let ROM execute
    await tick(dut.clkIn, 2000)

    for reg in (2, 6, 7, 8):
        dut.regAddr.value = reg
        await tick(dut.clkIn, 3)   # 2-FF debouncer + settle

        wr_cnt = int(dut.regWriteCount.value)
        rd_cnt = int(dut.regReadCount.value)
        last   = int(dut.lastWrittenValue.value)
        was_wr = bool(dut.regWasWritten.value)

        if was_wr:
            assert wr_cnt > 0, "write count should be >0"
            assert last != 0,  "lastWrittenValue should be non-zero"
            return  # success

    assert False, "No register showed write activity"


# ───────── EXTRA TEST 5 — PC behaviour (fixed) ───────────────────────
@cocotb.test()
async def test_pc_progression(dut):
    """PC should rise at least a couple steps, then fall into the 1↔2 loop."""
    cocotb.start_soon(Clock(dut.clkIn, CLK_PERIOD_NS, "ns", period_high=(CLK_PERIOD_NS+1)//2 if CLK_PERIOD_NS%2 else CLK_PERIOD_NS//2).start())
    await hw_reset(dut)
    dut.clkEnable.value = 1
    dut.regAddr.value   = 0          # debug port shows PC

    # Grab the first 6 PC values seen on clk
    pcs = []
    for _ in range(6):
        await RisingEdge(dut.clk)
        pcs.append(int(dut.regData.value))

    # Expect 0 → 1 → 2 strictly, then possible loop back to 1 or 2
    assert pcs[:3] == [0, 1, 2], f"Unexpected early PC sequence {pcs[:3]}"

    # Run longer and be sure we’re in the tight 1/2 loop
    await tick(dut.clk, 30)
    steady_pc = int(dut.regData.value)
    assert steady_pc in (1, 2), f"PC not in branch loop (got {steady_pc})"
    # Watch for 20 more cycles – it must stay in {1,2}
    for _ in range(20):
        await RisingEdge(dut.clk)
        assert int(dut.regData.value) in (1, 2), "PC escaped the loop"

# ───────── EXTRA TEST 6 — regReadCount grows (fixed) ─────────────────
@cocotb.test()
async def test_reg_read_counter(dut):
    """
    After reset the per-register read counters are zero.
    Let the CPU run; at least one of its frequently used registers
    (r2 is loaded early in the ROM) must show a non-zero read count.
    """
    cocotb.start_soon(Clock(dut.clkIn, CLK_PERIOD_NS, "ns", period_high=(CLK_PERIOD_NS+1)//2 if CLK_PERIOD_NS%2 else CLK_PERIOD_NS//2).start())
    await hw_reset(dut)

    target_reg = 2
    dut.regAddr.value = target_reg
    await tick(dut.clkIn, 3)                # settle through debouncer
    base_cnt = int(dut.regReadCount.value)

    # Run the CPU for a while
    RUN = 2000
    dut.clkEnable.value = 1
    await tick(dut.clkIn, RUN)

    # Sample again
    dut.regAddr.value = target_reg
    await tick(dut.clkIn, 3)
    new_cnt = int(dut.regReadCount.value)

    assert new_cnt > base_cnt, "regReadCount did not increase during execution"

