import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
import harness_library as hrs_lb
import random

@cocotb.test()
async def test_pulse_merge_0(dut):
   """Test the Pulse Merge module with edge cases and random data."""

   cocotb.start_soon(Clock(dut.clk, 10, unit='ns').start())

   # Debug mode
   debug = 0
   n_runs = 100
   
   INPUT_WIDTH = int(dut.INPUT_WIDTH.value) 
   COUNT_WIDTH = int(dut.COUNT_WIDTH.value)

   model = hrs_lb.PulseMergeModel(INPUT_WIDTH, COUNT_WIDTH)

   # Initialize DUT
   await hrs_lb.dut_init(dut)
   # Apply reset and enable
   await hrs_lb.reset_dut(dut.rst)
   model.reset()

   await RisingEdge(dut.clk)

   for i in range(n_runs):
      pulse_in = random.randint(0, 2**INPUT_WIDTH - 1)
      dut.pulse_in.value = pulse_in

      await RisingEdge(dut.clk)
      model.step(pulse_in)
      model_count, model_pulse = model.get_outputs()
      if debug:
         cocotb.log.info(f"[IN]  pulse_in: {pulse_in}")
         cocotb.log.info(f"[OUT] dut_pulse_out: {int(dut.pulse_out.value)}, dut_count_out: {int(dut.count_out.value)}")
         cocotb.log.info(f"[OUT] mod_pulse_out: {model_pulse}, mod_count_out: {model_count}")

      assert int(dut.pulse_out.value) == model_pulse, f"[MISMATCH] expected: {model_pulse}, but got:{int(dut.pulse_out.value)}"
      assert int(dut.count_out.value) == model_count, f"[MISMATCH] expected: {model_count}, but got:{int(dut.count_out.value)}"
   
   cocotb.log.info(f"All tests passed successfully.")
