
from cocotb.types import LogicArray as BinaryValue
from cocotb.triggers import FallingEdge, RisingEdge, Timer

CLK_HALF_PERIOD = 1
CLK_PERIOD = CLK_HALF_PERIOD * 2
CLK_TIME_UNIT = 'ns'

async def dut_init(dut):
    # iterate all the input signals and initialize with 0
    for signal in dut:
        try:
            signal.value = 0
        except Exception:
            pass

async def init_sim(dut):
    dut.reset_n.value = 1
    dut.init.value = 0
    dut.next.value = 0
    dut.block.value = 0

async def reset_dut(dut):
    dut.reset_n.value = 0
    await Timer(4 * CLK_HALF_PERIOD, unit=CLK_TIME_UNIT)
    dut.reset_n.value = 1

async def wait_ready(dut):
    while int(dut.ready.value) != 1:
        await FallingEdge(dut.clk)

async def single_block_test(dut, block: BinaryValue, expected: BinaryValue):
    dut.block.value = block
    dut.init.value = 1
    await Timer(CLK_PERIOD, unit=CLK_TIME_UNIT)

    dut.init.value = 0
    await wait_ready(dut)

    assert dut.digest.value == expected, "didn't get the expected digest output"

async def double_block_test(dut, blocks: list[BinaryValue], expected: list[BinaryValue]):
    dut.block.value = blocks[0]
    dut.init.value = 1
    await FallingEdge(dut.clk)

    dut.init.value = 0
    await wait_ready(dut)

    assert dut.digest.value == expected[0], "didn't get the expected digest output for block1"

    dut.block.value = blocks[1]
    dut.next.value = 1
    await FallingEdge(dut.clk)

    dut.next.value = 0
    await wait_ready(dut)

    assert dut.digest.value == expected[1], "didn't get the expected digest output for block2"

