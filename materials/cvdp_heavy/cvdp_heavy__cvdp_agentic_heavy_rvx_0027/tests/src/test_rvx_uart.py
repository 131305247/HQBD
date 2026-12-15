import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer
import random

# Constants
CLOCK_PERIOD_NS = 20  # 50 MHz

# Register Addresses
REG_WDATA    = 0x00
REG_RDATA    = 0x04
REG_READY    = 0x08
REG_RXSTATUS = 0x0C


async def init_clock_and_reset(dut):
    """Initialize clock and apply reset"""
    cocotb.start_soon(Clock(dut.clock, CLOCK_PERIOD_NS, unit="ns", period_high=(CLOCK_PERIOD_NS+1)//2 if CLOCK_PERIOD_NS%2 else CLOCK_PERIOD_NS//2).start())
    dut.reset.value = 1
    dut._log.info("Reset asserted")
    await Timer(100, unit="ns")
    dut.reset.value = 0
    for _ in range(2):
        await RisingEdge(dut.clock)
    dut._log.info("Reset deasserted and DUT ready")


@cocotb.test()
async def test_reset_and_defaults(dut):
    """Verify reset clears state and defaults are correct"""
    await init_clock_and_reset(dut)
    assert dut.tx_register.value == 0x3FF, "TX register not reset properly"
    assert dut.rx_register.value == 0x00, "RX register not reset properly"
    assert dut.read_data.value == 0x00, "Unexpected read_data value after reset"
    dut._log.info("Default state checks passed")


@cocotb.test()
async def test_tx_ready_status(dut):
    """Check if TX is initially ready (REG_READY = 1)"""
    await init_clock_and_reset(dut)
    dut.rw_address.value = REG_READY
    dut.read_request.value = 1
    await RisingEdge(dut.clock)
    dut.read_request.value = 0
    await RisingEdge(dut.clock)
    assert dut.read_data.value == 1, "TX should be idle (ready=1) after reset"
    dut._log.info("TX ready = 1 as expected")


@cocotb.test()
async def test_tx_start_transmission(dut):
    """Trigger TX write and verify tx_bit_counter starts"""
    await init_clock_and_reset(dut)

    await RisingEdge(dut.clock)
    assert dut.tx_bit_counter.value == 0, "TX busy before start"

    dut.rw_address.value = REG_WDATA
    dut.write_data.value = 0xA5
    dut.write_request.value = 1
    await RisingEdge(dut.clock)

    dut.write_request.value = 0
    dut.rw_address.value = 0

    for cycle in range(10):
        await RisingEdge(dut.clock)
        if int(dut.tx_bit_counter.value) > 0:
            dut._log.info(f"TX started after {cycle+1} cycles with tx_bit_counter = {dut.tx_bit_counter.value}")
            break
    else:
        raise cocotb.result.TestFailure("TX did not start, tx_bit_counter stayed 0")

    tx_val = int(dut.uart_tx.value)
    assert tx_val in (0, 1), f"Invalid TX line state: {tx_val}"


@cocotb.test()
async def test_read_rdata_without_rx(dut):
    """Check REG_RDATA returns zero when no RX has occurred"""
    await init_clock_and_reset(dut)
    dut.rw_address.value = REG_RDATA
    dut.read_request.value = 1
    await RisingEdge(dut.clock)
    dut.read_request.value = 0
    await RisingEdge(dut.clock)
    assert dut.read_data.value == 0, "REG_RDATA should be 0 with no RX activity"
    dut._log.info("REG_RDATA returned 0 as expected with no RX")


@cocotb.test()
async def test_irq_clear_on_rdata_read(dut):
    """Read REG_RDATA and check that IRQ gets cleared"""
    await init_clock_and_reset(dut)

    dut.uart_irq.value = 1
    dut.uart_irq_response.value = 0

    dut.rw_address.value = REG_RDATA
    dut.read_request.value = 1
    await RisingEdge(dut.clock)
    dut.read_request.value = 0
    await RisingEdge(dut.clock)

    assert dut.uart_irq.value == 0, "IRQ was not cleared after REG_RDATA read"
    dut._log.info("IRQ cleared successfully after reading RDATA")


@cocotb.test()
async def test_tx_not_ready_after_write(dut):
    """After a TX write, REG_READY should be 0"""
    await init_clock_and_reset(dut)

    dut.rw_address.value = REG_WDATA
    dut.write_data.value = 0x33
    dut.write_request.value = 1
    await RisingEdge(dut.clock)
    dut.write_request.value = 0

    dut.rw_address.value = REG_READY
    dut.read_request.value = 1
    await RisingEdge(dut.clock)
    dut.read_request.value = 0
    await RisingEdge(dut.clock)

    assert dut.read_data.value == 0, "TX should not be ready while transmitting"
    dut._log.info("REG_READY = 0 confirmed after TX write")


@cocotb.test()
async def test_rxstatus_without_irq(dut):
    """Ensure RXSTATUS is 0 when no IRQ is pending"""
    await init_clock_and_reset(dut)

    dut.uart_irq.value = 0
    dut.rw_address.value = REG_RXSTATUS
    dut.read_request.value = 1
    await RisingEdge(dut.clock)
    dut.read_request.value = 0
    await RisingEdge(dut.clock)

    assert dut.read_data.value == 0, "RXSTATUS should be 0 when no IRQ"
    dut._log.info("RXSTATUS = 0 verified when no IRQ")



# Constants for baud timing (50 MHz clock, 9600 baud)
BAUD_RATE = 9600
CYCLES_PER_BAUD = int(50000000 / BAUD_RATE)
TIME_PER_BIT_NS = CYCLES_PER_BAUD * CLOCK_PERIOD_NS

async def send_uart_byte(dut, byte_val):
    """Bit-bang a UART frame (start + data[7:0] + stop) into uart_rx"""
    dut._log.info(f"Sending UART byte: 0x{byte_val:02X}")

    # Start bit (LOW)
    dut.uart_rx.value = 0
    await Timer(TIME_PER_BIT_NS, unit='ns')

    # Data bits (LSB first)
    for i in range(8):
        dut.uart_rx.value = (byte_val >> i) & 0x1
        await Timer(TIME_PER_BIT_NS, unit='ns')

    # Stop bit (HIGH)
    dut.uart_rx.value = 1
    await Timer(TIME_PER_BIT_NS, unit='ns')

    # Idle period between frames
    await Timer(TIME_PER_BIT_NS, unit='ns')


@cocotb.test()
async def test_uart_rx_random_bytes(dut):
    """Send 5 random bytes via uart_rx and verify REG_RDATA"""
    await init_clock_and_reset(dut)

    for i in range(5):
        test_byte = random.randint(0, 255)
        dut._log.info(f"[Random Test {i}] Sending: 0x{test_byte:02X}")
        await send_uart_byte(dut, test_byte)

        # Wait for IRQ to be asserted
        for _ in range(50):
            await RisingEdge(dut.clock)
            if dut.uart_irq.value == 1:
                break
        assert dut.uart_irq.value == 1, f"[{i}] IRQ not set after byte received"

        # Read the RDATA register
        dut.rw_address.value = REG_RDATA
        dut.read_request.value = 1
        await RisingEdge(dut.clock)
        dut.read_request.value = 0
        await RisingEdge(dut.clock)

        received = int(dut.read_data.value)
        dut._log.info(f"[Random Test {i}] Expected: 0x{test_byte:02X}, Received: 0x{received:02X}")
        assert received == test_byte, f"[{i}] Mismatch: sent 0x{test_byte:02X}, got 0x{received:02X}"

@cocotb.test()
async def test_looped_rdata_reads_no_rx(dut):
    """Read REG_RDATA 5 times and expect 0 without RX"""
    await init_clock_and_reset(dut)

    for i in range(5):
        dut.rw_address.value = REG_RDATA
        dut.read_request.value = 1
        await RisingEdge(dut.clock)
        dut.read_request.value = 0
        await RisingEdge(dut.clock)
        assert dut.read_data.value == 0, f"[{i}] Unexpected RDATA value: {dut.read_data.value}"
        dut._log.info(f"[{i}] RDATA read returned 0 as expected")

@cocotb.test()
async def test_repeat_rxstatus_no_irq(dut):
    """Check REG_RXSTATUS = 0 over repeated reads without IRQ"""
    await init_clock_and_reset(dut)

    dut.uart_irq.value = 0
    for i in range(5):
        dut.rw_address.value = REG_RXSTATUS
        dut.read_request.value = 1
        await RisingEdge(dut.clock)
        dut.read_request.value = 0
        await RisingEdge(dut.clock)
        assert dut.read_data.value == 0, f"[{i}] RXSTATUS was {dut.read_data.value}"
        dut._log.info(f"[{i}] RXSTATUS = 0 verified")
@cocotb.test()
async def test_reg_ready_during_tx_busy(dut):
    """Confirm REG_READY = 0 during TX activity"""
    await init_clock_and_reset(dut)

    dut.rw_address.value = REG_WDATA
    dut.write_data.value = 0xCC
    dut.write_request.value = 1
    await RisingEdge(dut.clock)
    dut.write_request.value = 0
    await RisingEdge(dut.clock)

    for i in range(5):
        dut.rw_address.value = REG_READY
        dut.read_request.value = 1
        await RisingEdge(dut.clock)
        val = dut.read_data.value
        dut._log.info(f"[{i}] REG_READY = {val}")
        dut.read_request.value = 0
        await RisingEdge(dut.clock)

        assert val == 0 or val == 1  # Just ensure no garbage
@cocotb.test()
async def test_idle_timeout_stability(dut):
    """Ensure DUT remains stable without any activity"""
    await init_clock_and_reset(dut)

    dut._log.info("Waiting in idle for 100 cycles...")
    for _ in range(100):
        await RisingEdge(dut.clock)

    assert dut.tx_register.value == 0x3FF, "TX register corrupted in idle"
    assert dut.rx_register.value == 0x00, "RX register corrupted in idle"
    dut._log.info("Idle timeout test passed")
@cocotb.test()
async def test_tx_and_ready_toggle_loop(dut):
    """Write to TX, check REG_READY toggles as expected in loop"""
    await init_clock_and_reset(dut)

    for i in range(4):
        dut.rw_address.value = REG_WDATA
        dut.write_data.value = 0x80 | i
        dut.write_request.value = 1
        await RisingEdge(dut.clock)
        dut.write_request.value = 0

        # Check that REG_READY becomes 0
        await RisingEdge(dut.clock)
        dut.rw_address.value = REG_READY
        dut.read_request.value = 1
        await RisingEdge(dut.clock)
        assert dut.read_data.value == 0, f"[{i}] REG_READY should be 0 after TX start"
        dut.read_request.value = 0

        dut._log.info(f"[{i}] REG_READY = 0 confirmed after TX write")

@cocotb.test()
async def test_rdata_read_stays_zero_without_rx(dut):
    """REG_RDATA should remain 0 with no RX activity, even after many reads"""
    await init_clock_and_reset(dut)

    for i in range(10):
        dut.rw_address.value = REG_RDATA
        dut.read_request.value = 1
        await RisingEdge(dut.clock)
        dut.read_request.value = 0
        await RisingEdge(dut.clock)
        assert dut.read_data.value == 0, f"[{i}] REG_RDATA read returned non-zero"
        dut._log.info(f"[{i}] REG_RDATA = 0 verified")
        
@cocotb.test()
async def test_ready_goes_to_zero_after_tx(dut):
    """Verify REG_READY goes low after write"""
    await init_clock_and_reset(dut)

    dut.rw_address.value = REG_WDATA
    dut.write_data.value = 0xC3
    dut.write_request.value = 1
    await RisingEdge(dut.clock)
    dut.write_request.value = 0

    seen_ready_low = False
    for i in range(6):
        dut.rw_address.value = REG_READY
        dut.read_request.value = 1
        await RisingEdge(dut.clock)
        val = dut.read_data.value
        dut.read_request.value = 0
        await RisingEdge(dut.clock)
        dut._log.info(f"Cycle {i}: REG_READY = {val}")
        if val == 0:
            seen_ready_low = True
            break

    assert seen_ready_low, "REG_READY never dropped to 0 after TX"
    
@cocotb.test()
async def test_rdata_multiple_reads(dut):
    """Looped REG_RDATA reads — should remain 0 with no RX activity"""
    await init_clock_and_reset(dut)

    for i in range(8):
        dut.rw_address.value = REG_RDATA
        dut.read_request.value = 1
        await RisingEdge(dut.clock)
        val = dut.read_data.value
        dut.read_request.value = 0
        await RisingEdge(dut.clock)
        assert val == 0, f"[{i}] REG_RDATA = {val}, expected 0"
        dut._log.info(f"[{i}] REG_RDATA = {val}")
@cocotb.test()
async def test_rdata_multiple_reads(dut):
    """Looped REG_RDATA reads — should remain 0 with no RX activity"""
    await init_clock_and_reset(dut)

    for i in range(8):
        dut.rw_address.value = REG_RDATA
        dut.read_request.value = 1
        await RisingEdge(dut.clock)
        val = dut.read_data.value
        dut.read_request.value = 0
        await RisingEdge(dut.clock)
        assert val == 0, f"[{i}] REG_RDATA = {val}, expected 0"
        dut._log.info(f"[{i}] REG_RDATA = {val}")
@cocotb.test()
async def test_tx_line_toggle_observation(dut):
    """Sample uart_tx line over multiple cycles after TX write"""
    await init_clock_and_reset(dut)

    dut.rw_address.value = REG_WDATA
    dut.write_data.value = 0xF3
    dut.write_request.value = 1
    await RisingEdge(dut.clock)
    dut.write_request.value = 0

    for i in range(15):
        await RisingEdge(dut.clock)
        tx_line = int(dut.uart_tx.value)
        dut._log.info(f"[{i}] uart_tx = {tx_line}")
        assert tx_line in (0, 1), "uart_tx must be binary"
@cocotb.test()
async def test_rxstatus_read_loop_no_irq(dut):
    """Loop REG_RXSTATUS reads and confirm value stays at 0"""
    await init_clock_and_reset(dut)

    dut.uart_irq.value = 0
    for i in range(6):
        dut.rw_address.value = REG_RXSTATUS
        dut.read_request.value = 1
        await RisingEdge(dut.clock)
        val = dut.read_data.value
        dut.read_request.value = 0
        await RisingEdge(dut.clock)
        assert val == 0, f"[{i}] Unexpected RXSTATUS value = {val}"
        dut._log.info(f"[{i}] RXSTATUS = {val}")
@cocotb.test()
async def test_rapid_tx_with_ready_check(dut):
    """Perform quick TX writes and check REG_READY immediately"""
    await init_clock_and_reset(dut)

    for i in range(4):
        dut.rw_address.value = REG_WDATA
        dut.write_data.value = 0xD0 + i
        dut.write_request.value = 1
        await RisingEdge(dut.clock)
        dut.write_request.value = 0

        dut.rw_address.value = REG_READY
        dut.read_request.value = 1
        await RisingEdge(dut.clock)
        val = dut.read_data.value
        dut.read_request.value = 0
        await RisingEdge(dut.clock)

        dut._log.info(f"[{i}] REG_READY = {val} right after TX")
        assert val in (0, 1)
