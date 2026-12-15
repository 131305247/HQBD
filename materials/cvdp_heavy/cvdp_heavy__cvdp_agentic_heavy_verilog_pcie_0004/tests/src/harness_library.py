import cocotb
from cocotb.triggers import FallingEdge, RisingEdge, Timer
import random

async def dut_init(dut):
    # iterate all the input signals and initialize with 0
    for signal in dut:
        try:
            signal.value = 0
        except Exception:
            pass

# Reset the DUT (design under test)
async def reset_dut(reset_n, duration_ns=10):
    reset_n.value = 1
    await Timer(duration_ns, unit="ns")
    reset_n.value = 0
    await Timer(duration_ns, unit='ns')
    reset_n._log.debug("Reset complete")   

class PulseMergeModel:
    def __init__(self, input_width=2, count_width=4):
        self.INPUT_WIDTH = input_width
        self.COUNT_WIDTH = count_width
        self.count_reg = 0
        self.pulse_reg = 0
        self.new_pulses = 0 
        self.reset()

    def reset(self):
        """Reset the internal state."""
        self.count_reg = 0
        self.pulse_reg = 0

    def _int_to_bits(self, val):
        """Convert an integer to a list of bits (LSB first)."""
        return [(val >> i) & 1 for i in range(self.INPUT_WIDTH)]
    
    def step(self, pulse_in):
        """
        Simulate one clock cycle.

        :param pulse_in: Either a list of bits or an integer with INPUT_WIDTH bits.
        """
        # Convert int to bit list if needed
        if isinstance(pulse_in, int):
            pulse_in_bits = self._int_to_bits(pulse_in)

        # Update pulse output
        self.pulse_reg = int(self.count_reg > 0)

        # Consume one pulse if present
        if self.count_reg > 0:
            self.count_reg -= 1

        # Add new pulses
        self.count_reg += self.new_pulses
        self.count_reg = self.count_reg % ((1 << self.COUNT_WIDTH))

        # Count new pulses
        self.new_pulses = sum(bool(p) for p in pulse_in_bits)

    def get_outputs(self):
        """
        Get the outputs of the module.

        :return: Tuple (count_out, pulse_out)
        """
        return self.count_reg, self.pulse_reg
