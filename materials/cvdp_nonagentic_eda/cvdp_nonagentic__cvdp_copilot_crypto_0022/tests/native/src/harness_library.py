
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
    dut.encdec.value = 0
    dut.next.value = 0
    dut.key.value = 0
    dut.block.value = 0

async def reset_dut(dut):
    dut.reset_n.value = 0
    await Timer(2 * CLK_PERIOD, unit=CLK_TIME_UNIT)
    dut.reset_n.value = 1

async def wait_ready(dut):
    while int(dut.ready.value) != 1:
        await FallingEdge(dut.clk)

async def block_test(dut, key: BinaryValue, block: BinaryValue, ciphertext: BinaryValue):
    dut.key.value = key
    dut.encdec.value = 1
    dut.block.value = block
    dut.next.value = 1
    await Timer(CLK_PERIOD, unit=CLK_TIME_UNIT)

    dut.next.value = 0
    await wait_ready(dut)

    assert dut.result.value == ciphertext, "didn't get the expected ciphertext result"

    dut.block.value = ciphertext
    dut.encdec.value = 0
    dut.next.value = 1
    await Timer(CLK_PERIOD, unit=CLK_TIME_UNIT)

    dut.next.value = 0
    await wait_ready(dut)

    assert dut.result.value == block, "didn't get the expected block result"
