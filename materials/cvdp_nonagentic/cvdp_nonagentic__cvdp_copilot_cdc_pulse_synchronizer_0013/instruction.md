Modify the existing `cdc_pulse_synchronizer` module to handle multiple pulse signals simultaneously. The updated module must independently synchronize multiple single-cycle pulses from a source to a destination clock domain, ensuring reliable synchronization for each channel using the CDC pulse synchronization method.

---

### **Specification**

#### **Interface Ports**:
1. `src_clock` (1-bit, Input):  
   - Positive-edge-triggered clock signal for the source domain.
2. `des_clock` (1-bit, Input):  
   - Positive-edge-triggered clock signal for the destination domain.
3. `rst_in` (1-bit, Input):  
   - An asynchronous active HIGH reset signal initializes all signals including output `des_pulse` to zero.
4. `src_pulse` (NUM_CHANNELS-bit, Input):  
   - Vector of single-cycle pulse signals (`NUM_CHANNELS` wide) in the source clock domain. Each bit represents a pulse for a unique channel.
5. `des_pulse` (NUM_CHANNELS-bit, Output):  
   - Vector of synchronized single-cycle pulse signals (`NUM_CHANNELS` wide) in the destination clock domain. Each bit corresponds to a synchronized pulse for a unique channel.

#### **Functionality**:
1. The modified module (`cdc_pulse_synchronizer`) must:
   - Detect a single-cycle pulse on each bit of `src_pulse` in the source clock domain.
   - Independently generate a corresponding synchronized single-cycle pulse for each channel in the destination clock domain (`des_pulse`).
2. The synchronization process for each channel must:
   - Convert the `src_pulse` of each channel to a toggle signal in the source domain.
   - Transfer each toggle signal to the destination clock domain using a double-flop synchronizer for each channel.
   - Detect the rising edge of the synchronized toggle for each channel in the destination domain to generate the respective `des_pulse`.
3. Latency:
   - The module must introduce a maximum of three clock cycles latency in the destination clock domain from `src_pulse` to `des_pulse` for each channel.
4. Parameterization:
   -  Introduce a parameter `NUM_CHANNELS` to define the number of independent pulse channels.
   - Modified RTL code should dynamically support any number of channels based on the value of `NUM_CHANNELS`.

---

### **Waveform Example**:

```wavedrom
{
  "signal": [
    {"name": "src_clock", "wave": "01010101010101010101010"},
    {"name": "des_clock", "wave": "10.1.0.1.0.1.0.1.0.1.0."},
    {"name": "rst_in", "wave": "10....................."},
    {"name": "src_pulse[0]", "wave": "01.0..................."},
    {"name": "src_pulse[1]", "wave": "0..1.0................."},
    {"name": "src_pulse[2]", "wave": "0......1.0............."},
    {"name": "src_pulse[3]", "wave": "0......1.0............."},
    {"name": "des_pulse[0]", "wave": "0......1...0..........."},
    {"name": "des_pulse[1]", "wave": "0..........1...0......."},
    {"name": "des_pulse[2]", "wave": "0..............1...0..."},
    {"name": "des_pulse[3]", "wave": "0..............1...0..."}
  ],
  "config": {
    "hscale": 1
  },
  "head": {
    "text": "Functionality with src_clock = 100MHz, des_clock = 50MHz, NUM_CHANNELS = 4"
  }
}
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
