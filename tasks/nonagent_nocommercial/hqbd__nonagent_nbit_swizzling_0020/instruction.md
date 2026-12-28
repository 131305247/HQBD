Modify the `nbit_swizzling` module to incorporate Hamming ECC (Error-Correcting Code) for the input `data_in`, this module generates an additional output `ecc_out` that encodes the input data with parity bits for error detection and correction. The RTL module must also be modified based on the following requirements.

**Local Parameter:**
- PARITY_BITS = $clog2(`DATA_WIDTH` + $clog2(`DATA_WIDTH`) + 1)

**output:**
- ecc_out ([`DATA_WIDTH` + $clog2(`DATA_WIDTH`):0]) : Encoded output with parity bits.

## Specification:
### Hamming ECC Generation
1. **Parity Bit Calculation**
   - Calculate the number of parity bits: $clog2(`DATA_WIDTH` + $clog2(`DATA_WIDTH`) + 1)
   - Use XOR logic to compute each parity bit for error detection and correction.

2. **Parity Bit Placement**
   - Insert parity bits at positions that are powers of 2.
   - Fill remaining positions with bits from `data_in`.
3. **Encoded Output**
   - Combine `data_in` and the parity bits into `ecc_out` of size `DATA_WIDTH` + `PARITY_BITS`.

**Example:**
`DATA_WIDTH` = 16

```
{"signal": [
  { "name": "data_in[DATA_WIDTH-1:0]", "wave": "x.=.=.=.=.=.=.=.=.x", "data": ["2a5c","2cbe","2df9","32cb","34d0","47f6","410a","2859"] },
  { "name": "sel[1:0]", "wave": "x.=.=.=.=.=.=.=.=.x", "data": ["0","0","1","1","2","2","3","3"] },
  { "name": "data_out[DATA_WIDTH:0]", "wave": "x.=.=.=.=.=.=.=.=.x", "data": ["13a54","17d34","0b49f","04cd3","0c2b0","02ef6","08205","014a6"] },
  { "name": "ecc_out[DATA_WIDTH + $clog2(DATA_WIDTH):0]", "wave": "x.=.=.=.=.=.=.=.=.x", "data": ["0525eb","054b7a","055f44","062cd5","064d00","08ffbb","0890d3","05054c"] },
{ "name": "DATA_WIDTH", "wave": "x.=...............x", "data": ["16"] }
],
"head": {
"text": "Module:: nbit_swizzling, data_in and data_out represented in hex format"
}
}
```



## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
