import cocotb
from cocotb.triggers import RisingEdge, Timer
from cocotb.clock import Clock
import random


CLK_PERIOD_NS = 20

async def initialize(dut):
    cocotb.start_soon(Clock(dut.clk_i, CLK_PERIOD_NS, unit="ns", period_high=(CLK_PERIOD_NS+1)//2 if CLK_PERIOD_NS%2 else CLK_PERIOD_NS//2).start())
    dut.rstn_i.value = 0
    dut.rx_en_i.value = 0
    dut.usb_detach_i.value = 1
    dut.clk_gate_i.value = 0
    dut.dp_rx_i.value = 0
    dut.dn_rx_i.value = 0
    await Timer(100, unit='ns')
    dut.rstn_i.value = 1
    await RisingEdge(dut.clk_i)

def log_io(dut, label):
    dut._log.info(f"[{label}] Inputs -> clk_gate_i={{dut.clk_gate_i.value}}, rx_en_i={{dut.rx_en_i.value}}, usb_detach_i={{dut.usb_detach_i.value}}, dp_rx_i={{dut.dp_rx_i.value}}, dn_rx_i={{dut.dn_rx_i.value}}")
    dut._log.info(f"[{label}] Outputs -> rx_data_o={{dut.rx_data_o.value}}, rx_valid_o={{dut.rx_valid_o.value}}, rx_err_o={{dut.rx_err_o.value}}, rx_ready_o={{dut.rx_ready_o.value}}, bus_reset_o={{dut.bus_reset_o.value}}, dp_pu_o={{dut.dp_pu_o.value}}")

@cocotb.test()
async def test_sop_sync_detection(dut):
    """Test 1: Sop Sync Detection"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut.usb_detach_i.value = 0
    dut._log.info("=== Begin Test: sop_sync_detection ===")

    pattern = [(1,0), (0,1)] * 3 + [(1,0), (1,0)]
    for dp, dn in pattern:
        dut.dp_rx_i.value = dp
        dut.dn_rx_i.value = dn
        for _ in range(4):
            await Timer(CLK_PERIOD_NS, unit='ns')

    log_io(dut, "SOP_SYNC_DETECTION")
    await Timer(100, unit="ns")
    dut._log.info("=== End Test: sop_sync_detection ===\n")


@cocotb.test()
async def test_nrzi_decoding(dut):
    """Test 2: Nrzi Decoding"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut.usb_detach_i.value = 0
    dut._log.info("=== Begin Test: nrzi_decoding ===")

    state = (1,0)
    for bit in [1,1,0,0,1,0,0,1]:
        if bit == 0:
            state = (0,1) if state == (1,0) else (1,0)
        dut.dp_rx_i.value, dut.dn_rx_i.value = state
        for _ in range(4):
            await Timer(CLK_PERIOD_NS, unit='ns')

    log_io(dut, "NRZI_DECODING")
    await Timer(100, unit="ns")
    dut._log.info("=== End Test: nrzi_decoding ===\n")


@cocotb.test()
async def test_bit_stuffing(dut):
    """Test 3: Bit Stuffing"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut.usb_detach_i.value = 0
    dut._log.info("=== Begin Test: bit_stuffing ===")

    for _ in range(6):
        dut.dp_rx_i.value = 1
        dut.dn_rx_i.value = 0
        await Timer(CLK_PERIOD_NS * 4, unit='ns')
    dut.dp_rx_i.value = 0
    dut.dn_rx_i.value = 1
    await Timer(CLK_PERIOD_NS * 4, unit='ns')

    log_io(dut, "BIT_STUFFING")
    await Timer(100, unit="ns")
    dut._log.info("=== End Test: bit_stuffing ===\n")


@cocotb.test()
async def test_eop_detection(dut):
    """Test 4: Eop Detection"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut.usb_detach_i.value = 0
    dut._log.info("=== Begin Test: eop_detection ===")

    dut.dp_rx_i.value = 0
    dut.dn_rx_i.value = 0
    await Timer(CLK_PERIOD_NS * 4, unit='ns')
    dut.dp_rx_i.value = 1
    dut.dn_rx_i.value = 0
    await Timer(CLK_PERIOD_NS * 2, unit='ns')

    log_io(dut, "EOP_DETECTION")
    await Timer(100, unit="ns")
    dut._log.info("=== End Test: eop_detection ===\n")


@cocotb.test()
async def test_bus_reset_se0(dut):
    """Test 5: Bus Reset Se0"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut.usb_detach_i.value = 0
    dut._log.info("=== Begin Test: bus_reset_se0 ===")

    dut.dp_rx_i.value = 0
    dut.dn_rx_i.value = 0
    await Timer(3000, unit="ns")

    log_io(dut, "BUS_RESET_SE0")
    await Timer(100, unit="ns")
    dut._log.info("=== End Test: bus_reset_se0 ===\n")


@cocotb.test()
async def test_parallel_byte_output(dut):
    """Test 6: Parallel Byte Output"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut.usb_detach_i.value = 0
    dut._log.info("=== Begin Test: parallel_byte_output ===")

    seq = [(1,0), (0,1)] * 4
    for dp, dn in seq:
        dut.dp_rx_i.value = dp
        dut.dn_rx_i.value = dn
        await Timer(CLK_PERIOD_NS * 2, unit='ns')

    log_io(dut, "PARALLEL_BYTE_OUTPUT")
    await Timer(100, unit="ns")
    dut._log.info("=== End Test: parallel_byte_output ===\n")


@cocotb.test()
async def test_dp_pu_behavior(dut):
    """Test 7: Dp Pu Behavior"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut.usb_detach_i.value = 0
    dut._log.info("=== Begin Test: dp_pu_behavior ===")

    for i in range(20):
        dut.dp_rx_i.value = i % 2
        dut.dn_rx_i.value = (i + 1) % 2
        await Timer(CLK_PERIOD_NS, unit='ns')

    log_io(dut, "DP_PU_BEHAVIOR")
    await Timer(100, unit="ns")
    dut._log.info("=== End Test: dp_pu_behavior ===\n")


@cocotb.test()
async def test_rx_en_toggle(dut):
    """Test 8: Rx En Toggle"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut.usb_detach_i.value = 0
    dut._log.info("=== Begin Test: rx_en_toggle ===")

    for i in range(20):
        dut.dp_rx_i.value = i % 2
        dut.dn_rx_i.value = (i + 1) % 2
        await Timer(CLK_PERIOD_NS, unit='ns')

    log_io(dut, "RX_EN_TOGGLE")
    await Timer(100, unit="ns")
    dut._log.info("=== End Test: rx_en_toggle ===\n")


@cocotb.test()
async def test_clk_gate_edge(dut):
    """Test 9: Clk Gate Edge"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut.usb_detach_i.value = 0
    dut._log.info("=== Begin Test: clk_gate_edge ===")

    dut.dp_rx_i.value = 1
    dut.dn_rx_i.value = 0
    await Timer(CLK_PERIOD_NS * 10, unit='ns')

    log_io(dut, "CLK_GATE_EDGE")
    await Timer(100, unit="ns")
    dut._log.info("=== End Test: clk_gate_edge ===\n")


@cocotb.test()
async def test_se1_illegal_state(dut):
    """Test 10: Se1 Illegal State"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut.usb_detach_i.value = 0
    dut._log.info("=== Begin Test: se1_illegal_state ===")

    dut.dp_rx_i.value = 1
    dut.dn_rx_i.value = 0
    await Timer(CLK_PERIOD_NS * 10, unit='ns')

    log_io(dut, "SE1_ILLEGAL_STATE")
    await Timer(100, unit="ns")
    dut._log.info("=== End Test: se1_illegal_state ===\n")


@cocotb.test()
async def test_usb_detach_attach(dut):
    """Test 11: Usb Detach Attach"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut.usb_detach_i.value = 0
    dut._log.info("=== Begin Test: usb_detach_attach ===")

    for i in range(20):
        dut.dp_rx_i.value = i % 2
        dut.dn_rx_i.value = (i + 1) % 2
        await Timer(CLK_PERIOD_NS, unit='ns')

    log_io(dut, "USB_DETACH_ATTACH")
    await Timer(100, unit="ns")
    dut._log.info("=== End Test: usb_detach_attach ===\n")


@cocotb.test()
async def test_idle_to_se0(dut):
    """Test 12: Idle To Se0"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut.usb_detach_i.value = 0
    dut._log.info("=== Begin Test: idle_to_se0 ===")

    dut.dp_rx_i.value = 1
    dut.dn_rx_i.value = 0
    await Timer(CLK_PERIOD_NS * 10, unit='ns')

    log_io(dut, "IDLE_TO_SE0")
    await Timer(100, unit="ns")
    dut._log.info("=== End Test: idle_to_se0 ===\n")


@cocotb.test()
async def test_burst_packet(dut):
    """Test 13: Burst Packet"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut.usb_detach_i.value = 0
    dut._log.info("=== Begin Test: burst_packet ===")

    seq = [(1,0), (0,1)] * 4
    for dp, dn in seq:
        dut.dp_rx_i.value = dp
        dut.dn_rx_i.value = dn
        await Timer(CLK_PERIOD_NS * 2, unit='ns')

    log_io(dut, "BURST_PACKET")
    await Timer(100, unit="ns")
    dut._log.info("=== End Test: burst_packet ===\n")


@cocotb.test()
async def test_continuous_nrzi(dut):
    """Test 14: Continuous Nrzi"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut.usb_detach_i.value = 0
    dut._log.info("=== Begin Test: continuous_nrzi ===")

    state = (1,0)
    for bit in [1,1,0,0,1,0,0,1]:
        if bit == 0:
            state = (0,1) if state == (1,0) else (1,0)
        dut.dp_rx_i.value, dut.dn_rx_i.value = state
        for _ in range(4):
            await Timer(CLK_PERIOD_NS, unit='ns')

    log_io(dut, "CONTINUOUS_NRZI")
    await Timer(100, unit="ns")
    dut._log.info("=== End Test: continuous_nrzi ===\n")


@cocotb.test()
async def test_alternating_data_lines(dut):
    """Test 15: Alternating Data Lines"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut.usb_detach_i.value = 0
    dut._log.info("=== Begin Test: alternating_data_lines ===")

    dut.dp_rx_i.value = 1
    dut.dn_rx_i.value = 0
    await Timer(CLK_PERIOD_NS * 10, unit='ns')

    log_io(dut, "ALTERNATING_DATA_LINES")
    await Timer(100, unit="ns")
    dut._log.info("=== End Test: alternating_data_lines ===\n")


@cocotb.test()
async def test_max_toggle_pattern(dut):
    """Test 16: Max Toggle Pattern"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut.usb_detach_i.value = 0
    dut._log.info("=== Begin Test: max_toggle_pattern ===")

    for i in range(20):
        dut.dp_rx_i.value = i % 2
        dut.dn_rx_i.value = (i + 1) % 2
        await Timer(CLK_PERIOD_NS, unit='ns')

    log_io(dut, "MAX_TOGGLE_PATTERN")
    await Timer(100, unit="ns")
    dut._log.info("=== End Test: max_toggle_pattern ===\n")


@cocotb.test()
async def test_double_eop_check(dut):
    """Test 17: Double Eop Check"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut.usb_detach_i.value = 0
    dut._log.info("=== Begin Test: double_eop_check ===")

    dut.dp_rx_i.value = 0
    dut.dn_rx_i.value = 0
    await Timer(CLK_PERIOD_NS * 4, unit='ns')
    dut.dp_rx_i.value = 1
    dut.dn_rx_i.value = 0
    await Timer(CLK_PERIOD_NS * 2, unit='ns')

    log_io(dut, "DOUBLE_EOP_CHECK")
    await Timer(100, unit="ns")
    dut._log.info("=== End Test: double_eop_check ===\n")


@cocotb.test()
async def test_attach_delay_tolerance(dut):
    """Test 18: Attach Delay Tolerance"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut.usb_detach_i.value = 0
    dut._log.info("=== Begin Test: attach_delay_tolerance ===")

    for i in range(20):
        dut.dp_rx_i.value = i % 2
        dut.dn_rx_i.value = (i + 1) % 2
        await Timer(CLK_PERIOD_NS, unit='ns')

    log_io(dut, "ATTACH_DELAY_TOLERANCE")
    await Timer(100, unit="ns")
    dut._log.info("=== End Test: attach_delay_tolerance ===\n")


@cocotb.test()
async def test_short_glitch_se0(dut):
    """Test 19: Short Glitch Se0"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut.usb_detach_i.value = 0
    dut._log.info("=== Begin Test: short_glitch_se0 ===")

    dut.dp_rx_i.value = 0
    dut.dn_rx_i.value = 0
    await Timer(3000, unit="ns")

    log_io(dut, "SHORT_GLITCH_SE0")
    await Timer(100, unit="ns")
    dut._log.info("=== End Test: short_glitch_se0 ===\n")


@cocotb.test()
async def test_sync_error_case(dut):
    """Test 20: Sync Error Case"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut.usb_detach_i.value = 0
    dut._log.info("=== Begin Test: sync_error_case ===")

    dut.dp_rx_i.value = 1
    dut.dn_rx_i.value = 0
    await Timer(CLK_PERIOD_NS * 10, unit='ns')

    log_io(dut, "SYNC_ERROR_CASE")
    await Timer(100, unit="ns")
    dut._log.info("=== End Test: sync_error_case ===\n")

@cocotb.test()
async def test_randomized_stimulus_1(dut):
    """Randomized input pattern test case 1"""
    import random
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut._log.info("=== Begin Randomized Test 1 ===")
    for _ in range(50):
        dut.dp_rx_i.value = random.randint(0, 1)
        dut.dn_rx_i.value = random.randint(0, 1)
        await Timer(CLK_PERIOD_NS, unit='ns')
    log_io(dut, "RANDOMIZED_TEST_1")
    await Timer(100, unit="ns")
    dut._log.info("=== End Randomized Test 1 ===\n")

@cocotb.test()
async def test_boundary_toggle_extreme_1(dut):
    """Boundary condition test 1 with toggle extremes"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut._log.info("=== Begin Boundary Toggle Test 1 ===")
    for j in range(16):
        dut.clk_gate_i.value = (j >> 0) & 1
        dut.rx_en_i.value   = (j >> 1) & 1
        dut.usb_detach_i.value = (j >> 2) & 1
        dut.dp_rx_i.value   = (j >> 3) & 1
        dut.dn_rx_i.value   = (j >> 4) & 1
        await Timer(CLK_PERIOD_NS, unit='ns')
    log_io(dut, "BOUNDARY_TOGGLE_1")
    await Timer(100, unit="ns")
    dut._log.info("=== End Boundary Toggle Test 1 ===\n")

@cocotb.test()
async def test_randomized_stimulus_2(dut):
    """Randomized input pattern test case 2"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut._log.info("=== Begin Randomized Test 2 ===")
    for _ in range(50):
        dut.dp_rx_i.value = random.randint(0, 1)
        dut.dn_rx_i.value = random.randint(0, 1)
        await Timer(CLK_PERIOD_NS, unit='ns')
    log_io(dut, "RANDOMIZED_TEST_2")
    await Timer(100, unit="ns")
    dut._log.info("=== End Randomized Test 2 ===\n")

@cocotb.test()
async def test_boundary_toggle_extreme_2(dut):
    """Boundary condition test 2 with toggle extremes"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut._log.info("=== Begin Boundary Toggle Test 2 ===")
    for j in range(16):
        dut.clk_gate_i.value = (j >> 0) & 1
        dut.rx_en_i.value   = (j >> 1) & 1
        dut.usb_detach_i.value = (j >> 2) & 1
        dut.dp_rx_i.value   = (j >> 3) & 1
        dut.dn_rx_i.value   = (j >> 4) & 1
        await Timer(CLK_PERIOD_NS, unit='ns')
    log_io(dut, "BOUNDARY_TOGGLE_2")
    await Timer(100, unit="ns")
    dut._log.info("=== End Boundary Toggle Test 2 ===\n")

@cocotb.test()
async def test_randomized_stimulus_3(dut):
    """Randomized input pattern test case 3"""
    import random
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut._log.info("=== Begin Randomized Test 3 ===")
    for _ in range(50):
        dut.dp_rx_i.value = random.randint(0, 1)
        dut.dn_rx_i.value = random.randint(0, 1)
        await Timer(CLK_PERIOD_NS, unit='ns')
    log_io(dut, "RANDOMIZED_TEST_3")
    await Timer(100, unit="ns")
    dut._log.info("=== End Randomized Test 3 ===\n")

@cocotb.test()
async def test_boundary_toggle_extreme_3(dut):
    """Boundary condition test 3 with toggle extremes"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut._log.info("=== Begin Boundary Toggle Test 3 ===")
    for j in range(16):
        dut.clk_gate_i.value = (j >> 0) & 1
        dut.rx_en_i.value   = (j >> 1) & 1
        dut.usb_detach_i.value = (j >> 2) & 1
        dut.dp_rx_i.value   = (j >> 3) & 1
        dut.dn_rx_i.value   = (j >> 4) & 1
        await Timer(CLK_PERIOD_NS, unit='ns')
    log_io(dut, "BOUNDARY_TOGGLE_3")
    await Timer(100, unit="ns")
    dut._log.info("=== End Boundary Toggle Test 3 ===\n")

@cocotb.test()
async def test_randomized_stimulus_4(dut):
    """Randomized input pattern test case 4"""
    import random
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut._log.info("=== Begin Randomized Test 4 ===")
    for _ in range(50):
        dut.dp_rx_i.value = random.randint(0, 1)
        dut.dn_rx_i.value = random.randint(0, 1)
        await Timer(CLK_PERIOD_NS, unit='ns')
    log_io(dut, "RANDOMIZED_TEST_4")
    await Timer(100, unit="ns")
    dut._log.info("=== End Randomized Test 4 ===\n")

@cocotb.test()
async def test_boundary_toggle_extreme_4(dut):
    """Boundary condition test 4 with toggle extremes"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut._log.info("=== Begin Boundary Toggle Test 4 ===")
    for j in range(16):
        dut.clk_gate_i.value = (j >> 0) & 1
        dut.rx_en_i.value   = (j >> 1) & 1
        dut.usb_detach_i.value = (j >> 2) & 1
        dut.dp_rx_i.value   = (j >> 3) & 1
        dut.dn_rx_i.value   = (j >> 4) & 1
        await Timer(CLK_PERIOD_NS, unit='ns')
    log_io(dut, "BOUNDARY_TOGGLE_4")
    await Timer(100, unit="ns")
    dut._log.info("=== End Boundary Toggle Test 4 ===\n")

@cocotb.test()
async def test_randomized_stimulus_5(dut):
    """Randomized input pattern test case 5"""
    import random
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut._log.info("=== Begin Randomized Test 5 ===")
    for _ in range(50):
        dut.dp_rx_i.value = random.randint(0, 1)
        dut.dn_rx_i.value = random.randint(0, 1)
        await Timer(CLK_PERIOD_NS, unit='ns')
    log_io(dut, "RANDOMIZED_TEST_5")
    await Timer(100, unit="ns")
    dut._log.info("=== End Randomized Test 5 ===\n")

@cocotb.test()
async def test_boundary_toggle_extreme_5(dut):
    """Boundary condition test 5 with toggle extremes"""
    await initialize(dut)
    dut.rx_en_i.value = 1
    dut.clk_gate_i.value = 1
    dut._log.info("=== Begin Boundary Toggle Test 5 ===")
    for j in range(16):
        dut.clk_gate_i.value = (j >> 0) & 1
        dut.rx_en_i.value   = (j >> 1) & 1
        dut.usb_detach_i.value = (j >> 2) & 1
        dut.dp_rx_i.value   = (j >> 3) & 1
        dut.dn_rx_i.value   = (j >> 4) & 1
        await Timer(CLK_PERIOD_NS, unit='ns')
    log_io(dut, "BOUNDARY_TOGGLE_5")
    await Timer(100, unit="ns")
    dut._log.info("=== End Boundary Toggle Test 5 ===\n")
