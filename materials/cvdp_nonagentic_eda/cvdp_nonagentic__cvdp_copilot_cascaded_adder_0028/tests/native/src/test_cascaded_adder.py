import cocotb
from cocotb.triggers import  Timer, RisingEdge, ReadOnly
from cocotb.clock import Clock
import harness_library as util
import random

@cocotb.test()
async def test_cascaded_adder(dut):
    # Generate  random period clock 
    DUT_CLK = Clock(dut.clk, 10, unit="ns")
    cocotb.start_soon(DUT_CLK.start())
    dut._log.info(f"DUT_CLK STARTED")

    # Initialize DUT
    await util.dut_init(dut) 
    dut.srst.value = 1
    # Apply reset and enable
    await util.reset(dut)

    # Wait for a couple of cycles to stabilize
    for _ in range(2):
        await RisingEdge(dut.clk)

    # Dut parameters
    IN_DATA_WIDTH = int(dut.IN_DATA_WIDTH.value)
    IN_DATA_NS = int(dut.IN_DATA_NS.value)
    REG = int(dut.REG.value) & 0xFFFFFFFF  # Treat REG as unsigned 32-bit
    LATENCY = 2 + bin(REG).count('1')
    
    # overflow TC
    stimulus= util.random_stim_generator(IN_DATA_NS, IN_DATA_WIDTH, "DIRECT_MAX")
    input_data = stimulus[0]
    golden_output = stimulus[1]
    await RisingEdge(dut.clk)
    dut.i_data.value = input_data
    dut.i_valid.value = 1  
    await RisingEdge(dut.clk)
    dut.i_valid.value = 0

    latency = 0
    while (dut.o_valid.value != 1):
        await RisingEdge(dut.clk)
        latency = latency + 1

    assert latency == LATENCY, f"Valid output should have latency of {LATENCY} clk cycles"
    assert dut.o_data.value == golden_output , f"Outpud doesn't match golden output: dut_output {hex(dut.o_data.value)}, Expected output {hex(golden_output)}"
    

    for i in range(50):
        stimulus= util.random_stim_generator(IN_DATA_NS, IN_DATA_WIDTH, "RANDOM")
        input_data = stimulus[0]
        golden_output = stimulus[1]
        await RisingEdge(dut.clk)
        dut.i_data.value = input_data
        dut.i_valid.value = 1  
        await RisingEdge(dut.clk)
        dut.i_valid.value = 0

        latency = 0
        while (dut.o_valid.value != 1):
            await RisingEdge(dut.clk)
            latency = latency + 1

        assert latency == LATENCY, f"Valid output should have latency of {LATENCY} clk cycles"
        assert dut.o_data.value == golden_output , f"Outpud doesn't match golden output: dut_output {hex(dut.o_data.value)}, Expected output {hex(golden_output)}"  


    await util.reset(dut)
    for _ in range(2):
        await RisingEdge(dut.clk)
