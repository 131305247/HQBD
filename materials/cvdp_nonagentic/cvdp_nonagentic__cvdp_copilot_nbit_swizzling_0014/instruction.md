Modify `nbit_swizzling` module to support 1-bit parity in the output port. The RTL module has to be modified based on the following requirement.
- The RTL module generates a parity bit to the output, calculated using the XOR reduction of the input (`data_in`) and appended as the most significant bit (MSB) of `data_out`
- Modify the output port `data_out`  in the SystemVerilog RTL code to add an extra bit to accommodate a **parity bit**.

**Example:**

`DATA_WIDTH` = 16

````wavedrom
{"signal": [
  { "name": "data_in[DATA_WIDTH-1:0]", "wave": "x.=.=.=.=.=.=.=.=.x", "data": ["2a5c","2cbe","2df9","32cb","34d0","47f6","410a","2859"] },
  { "name": "sel[1:0]", "wave": "x.=.=.=.=.=.=.=.=.x", "data": ["0","0","1","1","2","2","3","3"] },
  { "name": "data_out[DATA_WIDTH:0]", "wave": "x.=.=.=.=.=.=.=.=.x", "data": ["13a54","17d34","0b49f","04cd3","0c2b0","02ef6","08205","014a6"] },
{ "name": "DATA_WIDTH", "wave": "x.=...............x", "data": ["16"] }
],
"head": {
"text": "Module:: nbit_swizzling, data_in and data_out represented in hex format"
}
}
````

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
