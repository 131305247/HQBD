import cocotb
from cocotb.triggers import RisingEdge, Timer
from cocotb.clock import Clock
import random

@cocotb.test()
async def test_rvx_top_module(dut):
    cocotb.start_soon(Clock(dut.clock, 10, unit='ns').start())
    dut.reset.value = 1
    dut.halt.value = 0
    await Timer(100, unit='ns')
    await RisingEdge(dut.clock)
    dut.reset.value = 0
    await RisingEdge(dut.clock)
    cocotb.log.info('Reset deasserted.')
    for _ in range(20):
        await RisingEdge(dut.clock)
    cocotb.log.info('Clock stabilization complete.')

    # GPIO Test Pattern 0
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 0: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 1
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 1: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 2
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 2: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 3
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 3: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 4
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 4: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 5
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 5: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 6
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 6: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 7
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 7: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 8
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 8: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 9
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 9: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 10
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 10: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 11
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 11: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 12
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 12: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 13
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 13: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 14
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 14: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 15
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 15: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 16
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 16: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 17
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 17: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 18
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 18: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 19
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 19: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 20
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 20: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 21
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 21: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 22
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 22: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 23
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 23: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 24
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 24: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 25
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 25: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 26
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 26: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 27
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 27: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 28
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 28: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # GPIO Test Pattern 29
    gpio_pattern = random.randint(0, (1 << len(dut.gpio_input)) - 1)
    dut.gpio_input.value = gpio_pattern
    await RisingEdge(dut.clock)
    await RisingEdge(dut.clock)
    cocotb.log.info(f'Test 29: GPIO input = {gpio_pattern}, output = {int(dut.gpio_output.value)}')

    # Bus Write 0
    dut.manager_rw_address.value = 0x80000000 + 0
    dut.manager_write_data.value = 0xA5A50000 | 0
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    # Bus Write 1
    dut.manager_rw_address.value = 0x80000000 + 4
    dut.manager_write_data.value = 0xA5A50000 | 1
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    # Dummy Bus Write 2
    dut.manager_rw_address.value = 0x80000000 + 8
    dut.manager_write_data.value = 0xA5A50000 | 2
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    # Dummy Bus Write 3
    dut.manager_rw_address.value = 0x80000000 + 12
    dut.manager_write_data.value = 0xA5A50000 | 3
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    # Dummy Bus Write 4
    dut.manager_rw_address.value = 0x80000000 + 16
    dut.manager_write_data.value = 0xA5A50000 | 4
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    # Dummy Bus Write 5
    dut.manager_rw_address.value = 0x80000000 + 20
    dut.manager_write_data.value = 0xA5A50000 | 5
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    # Dummy Bus Write 6
    dut.manager_rw_address.value = 0x80000000 + 24
    dut.manager_write_data.value = 0xA5A50000 | 6
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    # Dummy Bus Write 7
    dut.manager_rw_address.value = 0x80000000 + 28
    dut.manager_write_data.value = 0xA5A50000 | 7
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    # Dummy Bus Write 8
    dut.manager_rw_address.value = 0x80000000 + 32
    dut.manager_write_data.value = 0xA5A50000 | 8
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    # Dummy Bus Write 9
    dut.manager_rw_address.value = 0x80000000 + 36
    dut.manager_write_data.value = 0xA5A50000 | 9
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    # Dummy Bus Write 10
    dut.manager_rw_address.value = 0x80000000 + 40
    dut.manager_write_data.value = 0xA5A50000 | 10
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    # Dummy Bus Write 11
    dut.manager_rw_address.value = 0x80000000 + 44
    dut.manager_write_data.value = 0xA5A50000 | 11
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    # Dummy Bus Write 12
    dut.manager_rw_address.value = 0x80000000 + 48
    dut.manager_write_data.value = 0xA5A50000 | 12
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    # Dummy Bus Write 13
    dut.manager_rw_address.value = 0x80000000 + 52
    dut.manager_write_data.value = 0xA5A50000 | 13
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    # Dummy Bus Write 14
    dut.manager_rw_address.value = 0x80000000 + 56
    dut.manager_write_data.value = 0xA5A50000 | 14
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    # Dummy Bus Write 15
    dut.manager_rw_address.value = 0x80000000 + 60
    dut.manager_write_data.value = 0xA5A50000 | 15
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    # Dummy Bus Write 16
    dut.manager_rw_address.value = 0x80000000 + 64
    dut.manager_write_data.value = 0xA5A50000 | 16
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    # Dummy Bus Write 17
    dut.manager_rw_address.value = 0x80000000 + 68
    dut.manager_write_data.value = 0xA5A50000 | 17
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    # Dummy Bus Write 18
    dut.manager_rw_address.value = 0x80000000 + 72
    dut.manager_write_data.value = 0xA5A50000 | 18
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    # Dummy Bus Write 19
    dut.manager_rw_address.value = 0x80000000 + 76
    dut.manager_write_data.value = 0xA5A50000 | 19
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    # Dummy Bus Write 20
    dut.manager_rw_address.value = 0x80000000 + 80
    dut.manager_write_data.value = 0xA5A50000 | 20
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    # Dummy Bus Write 21
    dut.manager_rw_address.value = 0x80000000 + 84
    dut.manager_write_data.value = 0xA5A50000 | 21
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    # Dummy Bus Write 22
    dut.manager_rw_address.value = 0x80000000 + 88
    dut.manager_write_data.value = 0xA5A50000 | 22
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    # Dummy Bus Write 23
    dut.manager_rw_address.value = 0x80000000 + 92
    dut.manager_write_data.value = 0xA5A50000 | 23
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    # Dummy Bus Write 24
    dut.manager_rw_address.value = 0x80000000 + 96
    dut.manager_write_data.value = 0xA5A50000 | 24
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 100
    dut.manager_write_data.value = 0xA5A50000 | 25
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 104
    dut.manager_write_data.value = 0xA5A50000 | 26
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 108
    dut.manager_write_data.value = 0xA5A50000 | 27
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 112
    dut.manager_write_data.value = 0xA5A50000 | 28
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 116
    dut.manager_write_data.value = 0xA5A50000 | 29
    dut.manager_write_strobe.value = 0xF
    dut.manager_write_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_write_request.value = 0
    cocotb.log.info('Write transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 0
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 4
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 8
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 12
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 16
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 20
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 24
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 28
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 32
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 36
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 40
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 44
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 48
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 52
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 56
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 60
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 64
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 68
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 72
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 76
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 80
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 84
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 88
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 92
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 96
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 100
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 104
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 108
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 112
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    dut.manager_rw_address.value = 0x80000000 + 116
    dut.manager_read_request.value = 1
    await RisingEdge(dut.clock)
    dut.manager_read_request.value = 0
    cocotb.log.info('Read transaction issued.')

    # Final Wait
    for _ in range(50):
        await RisingEdge(dut.clock)
    cocotb.log.info('RVX full integration test complete.')
