Modify the `sync_serial_communication_tx_rx` module, by adding a parity bit feature for data integrity check and handling errors during data transmission and reception. The RTL module has to be modified based on the following requirements.

**1.Transmitter block(tx_block):**
- Add `parity` as an output signal.
- Compute `parity` using the XOR reduction operator (^) for the selected portion of `data_in` based on the `sel` input.
- Transmit the `parity` bit alongside serialized data.

**2.Receiver block(`rx_block):**
- Added the input signal `parity_in` to receive the transmitted parity bit.
- Added the new output signal `parity_error` to indicate parity mismatch during reception.
- Validate the received `parity_in` bit against the computed parity of the reconstructed data.
- The `parity_error` is HIGH when `parity_in` is not equal to the XOR(data_reg bits). It is LOW when `parity_in` equals the parity of XOR(data_reg bits)

**3. Sync_serial_communication_tx_rx:**
- `parity` is transmitted from `tx_block` to `rx_block` through `parity_in`.
- Add `parity_error` as a top-level output to indicate parity errors in communication.

**Example**

```wavedrom
{"signal": [
  {"name": "clk", "wave": "P..................................................................."},
  {"name": "reset_n", "wave": "..nh.............l.nh.....................l.nh..............l.nh...."},
  { "name": "sel[2:0]",  "wave": "x..=...............=.=......................==................=...x.", "data": ["001","000","010","000","001","000"] },
  { "name": "data_in[63:0]",  "wave": "x..=...............==.......................==................=...x.", "data": ["0000000000000074","16'h0","0000000000000081","8'h0","000000000000001f","64'h0"] },
  { "name": "data_out[63:0]",  "wave": "x..=............==.......................==..............=..=......x", "data": ["0000000000000000","74","00000000000000000","81","00000000000000000","1f","00000000000000000"] },
  { "name": "serial_clk",  "wave": "L......P.......l........P...............l.......P.......l..........."},
   { "name": "parity_error",  "wave": "0........................................................H..l......."},
    {"name": "done", "wave": "0...............Hl.......................Hl..............H..l......."}
],
  "head": {
    "text": "Module:: sync_erial_communication_tx_rx, data_in and data_out represented in hex format"
  }
}
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
