A submodule verification was executed using the testbench located in `/code/hardware/tests/`, targeting the RTL implementation found in `/code/hardware/src/`, and the behavior was not as expected. The top-level module under test is `input_comp`.

Fix the RTL to avoid partially dropping multi-flit packets:
   - The top level packet buffer output writing logic should not be changed.
   - The data to be written in the packet buffer write data internal register must be updated every clock, regardless of any input.
   - When not set by any logic, the signals below must be set to 0:
      - `pkt_buffer_write_r`
      - `pkt_valid`
      - `meta_valid`
      - `meta_data`
      - `pkt_sop`
      - `pkt_eop`
   - Add a packet drop logic: It resets to `0` and is only changed to `1` when the Ethernet packet is valid, at its start, and no packet buffer is available, that is, `emptylist_out_valid` is de-asserted. Make sure to change it back to `0` when `emptylist_out_valid` is asserted in the same Ethernet packet conditions.
   - All other data to be written in the outputs can only be changed when `eth_valid` is asserted.
   - The packet address internal register must be updated when:
      - When not at the start of the Ethernet packet, the packet address must be incremented by 1.
      - When at the start of the Ethernet packet, and there is a packet buffer available. It must be set to `(emptylist_out_data << 5)`.
   - When the internal register for the packet buffer address is updated, the packet buffer write must be updated to:
      - `1` when at the start of the packet, and there is a packet buffer available.
      - `!drop_pkt` when not at the start of the Ethernet packet.
   - An internal register for the `meta_data` flits logic should be updated:
      - Must reset to 0.
      - When the Ethernet packet is valid:
         - It should be incremented by `1` when the Ethernet packet is not at the start.
         - It should be set to 1 when at the start of the Ethernet packet and if there is a packet buffer available (`emptylist_out_valid` is asserted).
         - Must not be changed otherwise.
   - Change the condition to update the packet outputs so it changes only when `eth_eop` is high, no packet is being dropped, and no packet is going to be dropped in the next cycle. When these conditions are true, also update:
      - The `meta_data` packet ID to:
         - `emptylist_out_data` when at the start of the Ethernet packet, and there is a packet buffer available.
         - The stored packet ID that was captured at the start of the packet, and there was a packet buffer available.
      - The `meta_data` flits to the next flits internal register value.
      - `meta_valid` to 1.

The current RTL is failing in all tests performed in the testbench. Fix the required RTL files without changing the testbench files so that the tests that validate the `input_comp` module do not raise errors. You can remove/add or rename any internal signals as required to make the corrections (Remove any unused logic).

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
