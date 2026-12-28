
import cocotb
from cocotb.clock import Clock
from cocotb.types import LogicArray

def BinaryValue(value, n_bits=None, bigEndian=False):
    if isinstance(value, int):
        return value
    if isinstance(value, str):
        return int(value, 16) if all(c in '0123456789abcdefABCDEF' for c in value) else int(value, 2)
    return int(value)
import harness_library as hrs_lb


@cocotb.test()
async def test_dut(dut):
    """Main test function to call all tests."""
    cocotb.log.setLevel("DEBUG")
    cocotb.log.info("Starting test_dut...")

    await hrs_lb.dut_init(dut)
    await cocotb.start(Clock(dut.clk, hrs_lb.CLK_PERIOD, unit=hrs_lb.CLK_TIME_UNIT).start(start_high=False))

    await hrs_lb.init_sim(dut)
    await hrs_lb.reset_dut(dut)

    # TC1: Single block message: "abc".
    # tc1 = 512'h61626380000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000018;
    # res1 = 160'ha9993e364706816aba3e25717850c26c9cd0d89d;

    tc1 = int('61626380000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000018', 16)
    res1 = int('a9993e364706816aba3e25717850c26c9cd0d89d', 16)
    tc1_bin = BinaryValue(tc1, 512, False)
    res1_bin = BinaryValue(res1, 160, False)
    await hrs_lb.single_block_test(dut, tc1_bin, res1_bin)

    # TC2: Double block message.
    # "abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq"
    # tc2_1 = 512'h6162636462636465636465666465666765666768666768696768696A68696A6B696A6B6C6A6B6C6D6B6C6D6E6C6D6E6F6D6E6F706E6F70718000000000000000;
    # res2_1 = 160'hf4286818c37b27ae0408f581846771484a566572;
    # tc2_2 = 512'h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001C0;
    # res2_2 = 160'h84983e441c3bd26ebaae4aa1f95129e5e54670f1;

    tc2 = [
        int('6162636462636465636465666465666765666768666768696768696A68696A6B696A6B6C6A6B6C6D6B6C6D6E6C6D6E6F6D6E6F706E6F70718000000000000000', 16),
        int('000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001C0', 16)
    ]
    res2 = [
        int('f4286818c37b27ae0408f581846771484a566572', 16),
        int('84983e441c3bd26ebaae4aa1f95129e5e54670f1', 16)
    ]
    tc2_bin = [
        BinaryValue(tc2[0], 512, False),
        BinaryValue(tc2[1], 512, False)
    ]
    res2_bin = [
        BinaryValue(res2[0], 160, False),
        BinaryValue(res2[1], 160, False)
    ]
    await hrs_lb.double_block_test(dut, tc2_bin, res2_bin)

    cocotb.log.info("All tests passed.")
