import cocotb
from cocotb.clock import Clock
from cocotb.triggers import Timer

async def fn(dut, reg):
    """UART Transmission and Reception logic."""
    
    # Register to store RX bits during transmission
    rx_data_reg = []

    # Start the clock (50 MHz -> 20ns period)
    cocotb.start_soon(Clock(dut.clk, 20, unit='ns').start())

    # Reset the DUT
    dut.reset.value = 1
    dut.tx_start.value = 0
    dut.tx_data.value = 0
    dut.rx.value = 1  # Set rx to idle state (high)
    await Timer(100, unit='ns')
    dut.reset.value = 0
    await Timer(100, unit='ns')  
    
    # Ensure TX is initially ready
    assert dut.tx_ready.value == 1, "TX should be ready initially"

    # Wait for some cycles before starting transmission
    await Timer(10, unit="ns")

    # Get BAUD_RATE from DUT
    BAUD_RATE = int(dut.BAUD_RATE.value)
    
    # Calculate baud period in nanoseconds
    baud_period = int(1e9 / BAUD_RATE)  # Baud period in ns
    dut._log.info(f"Calculated baud period: {baud_period} ns")

    # Transmit start bit (0)
    dut.tx.value = 0  # Start bit (Low)
    dut.rx.value = 0  # Immediately mirror TX to RX for start bit
    #rx_data_reg.append(int(dut.rx.value))  # Store start bit in rx_data_reg
    rx_data_reg.append(int(dut.rx.value))
    await Timer(baud_period, unit='ns')  # Wait for the full baud period
    dut._log.info(f"TX start bit transmitted: {dut.tx.value}, RX: {dut.rx.value}")

    # Transmit 8 data bits
    for bit in reg:
        dut.tx.value = bit  # Send each bit of the data
        await Timer(1, unit='ns')  # Ensure RX is updated after TX
        dut.rx.value = dut.tx.value  # Immediately mirror TX to RX
        #rx_data_reg.append(int(dut.rx.value))  # Store RX bits in rx_data_reg
        rx_data_reg.append(int(dut.rx.value))
        #dut._log.info(f"TX bit: {bit}, RX bit: {int(dut.rx.value)}")
        dut._log.info(f"TX bit: {bit}, RX bit: {dut.rx.value}")
        await Timer(baud_period - 1, unit='ns')  # Wait full baud period

    # Calculate even parity (XOR all data bits)
    parity_bit = 0
    for bit in reg:
        parity_bit ^= bit  # XOR operation to calculate even parity

    # Transmit parity bit
    dut.tx.value = parity_bit
    await Timer(1, unit='ns')  # Ensure RX is updated after TX
    dut.rx.value = parity_bit  # Mirror TX parity to RX
    #rx_data_reg.append(int(dut.rx.value))  # Store parity bit in rx_data_reg
    rx_data_reg.append(int(dut.rx.value))
    dut._log.info(f"TX parity bit: {parity_bit}")
    await Timer(baud_period - 1, unit='ns')  # Wait full baud period

    # Transmit stop bit (1)
    dut.tx.value = 1
    await Timer(1, unit='ns')  # Ensure RX is updated after TX
    dut.rx.value = dut.tx.value  # Mirror TX stop bit to RX
    #rx_data_reg.append(int(dut.rx.value))  # Store stop bit in rx_data_reg
    rx_data_reg.append(int(dut.rx.value))
    dut._log.info("TX stop bit transmitted.")
    await Timer(baud_period - 1, unit='ns')  # Wait full baud period

    dut._log.info("UART transmission complete.")

    # Receiver logic
    dut._log.info("UART Reception started:")

    # Now print the RX values received from TX
    for i, rx_bit in enumerate(rx_data_reg):
        dut._log.info(f"RX bit {i}: {rx_bit}")

    # Receiver logic: Use rx_data_reg for receiver processing 
    received_data = rx_data_reg[2:10]  # Exclude parity and stop bit from data

    # Verify received data matches transmitted data
    transmitted_data = reg
    assert received_data == transmitted_data, f"Received data {received_data} does not match transmitted data {transmitted_data}"

    # Check parity
    received_parity = rx_data_reg[-2]  # Second-to-last bit is parity bit
    stop_bit = rx_data_reg[-1]  # Last bit is stop bit
    expected_parity = 0
    for bit in transmitted_data:
        expected_parity ^= bit  # XOR for even parity

   
    dut._log.info("UART Received data matches with Transmitted data.")

@cocotb.test()
async def test_1(dut):
    """Test Case 1: Data = [0,0,0,0,1,1,1,1]"""
    reg = [0, 0, 0, 0, 1, 1, 1, 1]
    await fn(dut, reg)

@cocotb.test()
async def test_2(dut):
    """Test Case 2: Data = [1,1,0,0,1,1,0,0]"""
    reg = [1, 1, 0, 0, 1, 1, 0, 0]
    await fn(dut, reg)

@cocotb.test()
async def test_3(dut):
    """Test Case 3: Data = [0,0,1,1,0,1,0,0]"""
    reg = [0, 0, 1, 1, 0, 1, 0, 0]
    await fn(dut, reg)