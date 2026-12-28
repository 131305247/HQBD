The verification team has identified the following functional and protocol failures in our USB 2.0 full-speed PHY receiver RTL (`phy_rx.v`):

1. **No sync pattern detection or NRZI decoding**
   The receiver never detects the Start-of-Packet (`KJKJKJJK`) sync pattern and remains in idle. NRZI decoding does not operate; no transitions or bitstream recovery are observed from the USB line states.

2. **Bit stuffing removal and EOP detection failures**
   Bit stuffing logic is inoperative, resulting in corrupted or invalid output bitstreams. The End-of-Packet sequence (`SE0 → SE0 → J`) is never recognised, and the packet boundary signal (`rx_ready_o`) is not asserted.

3. **Stuck output data, status, and bus reset detection**
   Output data and status signals (`rx_data_o`, `rx_valid_o`, `rx_err_o`, `rx_ready_o`) are either stuck or incorrect. The module never asserts `bus_reset_o` on SE0 hold, and the pull-up enable (`dp_pu_o`) logic does not activate.

4. **FSM and sampling control are broken**
   All state machines (`rx_state_q`, `state_q`) are stuck in RESET, DETACHED, or idle, and never transition to receive or attach states. Clocks and sampling logic are misaligned; `clk_gate_i` and `sample_clk` do not coordinate, and the shift register and stuffing counter never update.

5. **Reset handling is ineffective**
   Internal registers do not initialise to valid idle states after reset, causing further protocol and data path failures.

You’ll find:

* The RTL source in `/code/usb_cdc/phy_rx.v`
* Revise the RTL implementation to produce a corrected, self-contained Verilog `phy_rx.v` module that fully conforms to the specification in `phy_rx_spec.md` and resolves the bugs.

Your task is to identify and fix the FSM, sampling, decoding, bit stuffing, and output logic to restore compliant USB PHY receiver operation and simulation coverage.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
