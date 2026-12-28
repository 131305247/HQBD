
import cocotb
from cocotb.triggers import RisingEdge, Timer
from cocotb.clock import Clock
import random


async def setup_clocks(dut):
    cocotb.start_soon(Clock(dut.clk_i, 83, unit="ns", period_high=42).start())
    cocotb.start_soon(Clock(dut.app_clk_i, 83, unit="ns", period_high=42).start())
    await Timer(1, unit='ns')

async def reset_dut(dut):
    dut.rstn_i.value = 0
    dut.app_rstn_i.value = 0
    dut.clk_gate_i.value = 0
    await Timer(200, unit='ns')
    dut.rstn_i.value = 1
    dut.app_rstn_i.value = 1
    await Timer(200, unit='ns')

async def app_write(dut, value):
    dut.app_in_data_i.value = value
    dut.app_in_valid_i.value = 1
    await RisingEdge(dut.app_clk_i)
    while not dut.app_in_ready_o.value:
        dut.clk_gate_i.value = 1
        await RisingEdge(dut.clk_i)
        dut.clk_gate_i.value = 0
        await RisingEdge(dut.app_clk_i)
    await RisingEdge(dut.app_clk_i)
    dut.app_in_valid_i.value = 0

async def sie_read_ack(dut, ack=False):
    dut.in_ready_i.value = 1
    dut.in_req_i.value = 0
    dut.in_data_ack_i.value = 1 if ack else 0
    dut.clk_gate_i.value = 1
    await RisingEdge(dut.clk_i)
    dut.clk_gate_i.value = 0
    dut.in_ready_i.value = 0
    dut.in_data_ack_i.value = 0

@cocotb.test()
async def fifo_reset_test(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: fifo_reset_test ###")
    cocotb.start_soon(Clock(dut.clk_i, 83, unit="ns", period_high=42).start())
    cocotb.start_soon(Clock(dut.app_clk_i, 83, unit="ns", period_high=42).start())
    await reset_dut(dut)

@cocotb.test()
async def single_write_read(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: single_write_read ###")
    await reset_dut(dut)
    await app_write(dut, 0xAB)
    await Timer(500, unit='ns')
    await sie_read_ack(dut, ack=True)

@cocotb.test()
async def multiple_data_write_read(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: multiple_data_write_read ###")
    await reset_dut(dut)
    for i in range(16):
        await app_write(dut, i)
    await Timer(500, unit='ns')
    for j in range(16):
        await sie_read_ack(dut, ack=(j % 2 == 0))

@cocotb.test()
async def ack_every_cycle_test(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: ack_every_cycle_test ###")
    await reset_dut(dut)
    for i in range(8):
        await app_write(dut, random.randint(0, 255))
    for j in range(8):
        await sie_read_ack(dut, ack=True)

@cocotb.test()
async def ack_every_3rd_cycle_test(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: ack_every_3rd_cycle_test ###")
    await reset_dut(dut)
    for i in range(12):
        await app_write(dut, i + 100)
    for j in range(12):
        await sie_read_ack(dut, ack=(j % 3 == 0))

@cocotb.test()
async def long_sequence_no_ack_test(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: long_sequence_no_ack_test ###")
    await reset_dut(dut)
    for i in range(32):
        await app_write(dut, random.randint(0, 255))
    for j in range(32):
        await sie_read_ack(dut, ack=False)

@cocotb.test()
async def alternating_ack_pattern_test(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: alternating_ack_pattern_test ###")
    await reset_dut(dut)
    for i in range(24):
        await app_write(dut, 0xFF - i)
    for j in range(24):
        await sie_read_ack(dut, ack=(j % 2 == 1))

@cocotb.test()
async def max_packet_fill_fifo_test(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: max_packet_fill_fifo_test ###")
    await reset_dut(dut)
    for i in range(64):
        await app_write(dut, i)
    await Timer(500, unit='ns')
    for j in range(64):
        await sie_read_ack(dut, ack=(j % 4 == 0))

@cocotb.test()
async def random_burst_test(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_burst_test ###")
    await reset_dut(dut)
    for burst in range(10):
        count = random.randint(5, 15)
        for i in range(count):
            await app_write(dut, random.randint(0, 255))
        for j in range(count):
            await sie_read_ack(dut, ack=(j % 2 == 0))
        await Timer(300, unit='ns')

@cocotb.test()
async def continuous_streaming_test(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: continuous_streaming_test ###")
    await reset_dut(dut)
    for cycle in range(100):
        await app_write(dut, random.randint(0, 255))
        await sie_read_ack(dut, ack=(cycle % 5 == 0))
        await Timer(50, unit='ns')


@cocotb.test()
async def random_pattern_test_0(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_0 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 0) % 256)
    for j in range(burst_len):
        ack = (j % 2 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_1(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_1 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 1) % 256)
    for j in range(burst_len):
        ack = (j % 3 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_2(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_2 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 2) % 256)
    for j in range(burst_len):
        ack = (j % 4 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_3(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_3 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 3) % 256)
    for j in range(burst_len):
        ack = (j % 5 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_4(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_4 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 4) % 256)
    for j in range(burst_len):
        ack = (j % 6 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_5(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_5 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 5) % 256)
    for j in range(burst_len):
        ack = (j % 2 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_6(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_6 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 6) % 256)
    for j in range(burst_len):
        ack = (j % 3 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_7(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_7 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 7) % 256)
    for j in range(burst_len):
        ack = (j % 4 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_8(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_8 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 8) % 256)
    for j in range(burst_len):
        ack = (j % 5 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_9(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_9 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 9) % 256)
    for j in range(burst_len):
        ack = (j % 6 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_10(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_10 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 10) % 256)
    for j in range(burst_len):
        ack = (j % 2 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_11(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_11 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 11) % 256)
    for j in range(burst_len):
        ack = (j % 3 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_12(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_12 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 12) % 256)
    for j in range(burst_len):
        ack = (j % 4 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_13(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_13 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 13) % 256)
    for j in range(burst_len):
        ack = (j % 5 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_14(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_14 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 14) % 256)
    for j in range(burst_len):
        ack = (j % 6 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_15(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_15 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 15) % 256)
    for j in range(burst_len):
        ack = (j % 2 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_16(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_16 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 16) % 256)
    for j in range(burst_len):
        ack = (j % 3 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_17(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_17 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 17) % 256)
    for j in range(burst_len):
        ack = (j % 4 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_18(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_18 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 18) % 256)
    for j in range(burst_len):
        ack = (j % 5 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_19(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_19 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 19) % 256)
    for j in range(burst_len):
        ack = (j % 6 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_20(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_20 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 20) % 256)
    for j in range(burst_len):
        ack = (j % 2 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_21(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_21 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 21) % 256)
    for j in range(burst_len):
        ack = (j % 3 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_22(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_22 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 22) % 256)
    for j in range(burst_len):
        ack = (j % 4 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_23(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_23 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 23) % 256)
    for j in range(burst_len):
        ack = (j % 5 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_24(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_24 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 24) % 256)
    for j in range(burst_len):
        ack = (j % 6 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_25(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_25 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 25) % 256)
    for j in range(burst_len):
        ack = (j % 2 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_26(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_26 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 26) % 256)
    for j in range(burst_len):
        ack = (j % 3 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_27(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_27 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 27) % 256)
    for j in range(burst_len):
        ack = (j % 4 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_28(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_28 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 28) % 256)
    for j in range(burst_len):
        ack = (j % 5 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')

@cocotb.test()
async def random_pattern_test_29(dut):
    await setup_clocks(dut)
    dut._log.info("### Running test: random_pattern_test_29 ###")
    await reset_dut(dut)
    burst_len = random.randint(10, 30)
    for i in range(burst_len):
        await app_write(dut, (i + 29) % 256)
    for j in range(burst_len):
        ack = (j % 6 == 0)
        await sie_read_ack(dut, ack=ack)
    await Timer(100, unit='ns')
