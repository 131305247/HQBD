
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

    # test(1, 128'h00000000_00000000_00000000_00000000,
    #      64'h00000000_00000000, 64'h818665aa_0d02dfda);
    await hrs_lb.block_test(
        dut,
        BinaryValue(int('00000000000000000000000000000000', 16), 128, False),
        BinaryValue(int('0000000000000000', 16), 64, False),
        BinaryValue(int('818665aa0d02dfda', 16), 64, False)
    )

    # test(2, 128'h00000000_00000000_00000000_00000000,
    #      64'hffffffff_ffffffff, 64'h604ae6ca_03c20ada);
    await hrs_lb.block_test(
        dut,
        BinaryValue(int('00000000000000000000000000000000', 16), 128, False),
        BinaryValue(int('ffffffffffffffff', 16), 64, False),
        BinaryValue(int('604ae6ca03c20ada', 16), 64, False)
    )

    # test(3, 128'hffffffff_ffffffff_00000000_00000000,
    #      64'h00000000_00000000, 64'h9fb51935_fc3df524);
    await hrs_lb.block_test(
        dut,
        BinaryValue(int('ffffffffffffffff0000000000000000', 16), 128, False),
        BinaryValue(int('0000000000000000', 16), 64, False),
        BinaryValue(int('9fb51935fc3df524', 16), 64, False)
    )

    # test(4, 128'h00000000_00000000_ffffffff_ffffffff,
    #      64'h00000000_00000000, 64'h78a54cbe_737bb7ef);
    await hrs_lb.block_test(
        dut,
        BinaryValue(int('0000000000000000ffffffffffffffff', 16), 128, False),
        BinaryValue(int('0000000000000000', 16), 64, False),
        BinaryValue(int('78a54cbe737bb7ef', 16), 64, False)
    )

    # test(5, 128'h00000000_00000000_fedcba98_76543210,
    #      64'h01234567_89abcdef, 64'hae25ad3c_a8fa9ccf);
    await hrs_lb.block_test(
        dut,
        BinaryValue(int('0000000000000000fedcba9876543210', 16), 128, False),
        BinaryValue(int('0123456789abcdef', 16), 64, False),
        BinaryValue(int('ae25ad3ca8fa9ccf', 16), 64, False)
    )

    # test(6, 128'h00112233_44556677_8899aabb_ccddeeff,
    #      64'h01234567_89abcdef, 64'hd6dcb597_8de756ee);
    await hrs_lb.block_test(
        dut,
        BinaryValue(int('00112233445566778899aabbccddeeff', 16), 128, False),
        BinaryValue(int('0123456789abcdef', 16), 64, False),
        BinaryValue(int('d6dcb5978de756ee', 16), 64, False)
    )

    # test(7, 128'h01122334_45566778_899aabbc_cddeeff0,
    #      64'h01234567_89abcdef, 64'h392f599f_46761cd3);
    await hrs_lb.block_test(
        dut,
        BinaryValue(int('0112233445566778899aabbccddeeff0', 16), 128, False),
        BinaryValue(int('0123456789abcdef', 16), 64, False),
        BinaryValue(int('392f599f46761cd3', 16), 64, False)
    )

    # test(8, 128'h01122334_45566778_899aabbc_cddeeff0,
    #      64'hf0123456_789abcde, 64'h4fb5e332_b9b409bb);
    await hrs_lb.block_test(
        dut,
        BinaryValue(int('0112233445566778899aabbccddeeff0', 16), 128, False),
        BinaryValue(int('f0123456789abcde', 16), 64, False),
        BinaryValue(int('4fb5e332b9b409bb', 16), 64, False)
    )

    #
    # test(9, 128'hd8cdb780_70b4c55a_818665aa_0d02dfda,
    #      64'h69c4e0d8_6a7b0430, 64'h43c6b256_d79de7e8);
    await hrs_lb.block_test(
        dut,
        BinaryValue(int('d8cdb78070b4c55a818665aa0d02dfda', 16), 128, False),
        BinaryValue(int('69c4e0d86a7b0430', 16), 64, False),
        BinaryValue(int('43c6b256d79de7e8', 16), 64, False)
    )

    cocotb.log.info("All tests passed.")
