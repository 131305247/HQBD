Identify the RTL blocks in the `load_store_unit` module where the LSU combines, sign-extends, and forwards data to the writeback stage in response to an execute unit's **data cache halfword-load request** with **sign extension**, specifically for a **misaligned address (0xC3)**. Provide 4 code blocks corresponding to the following steps, excluding procedural block declarations and irrelevant conditions.

1. The `load_store_unit` detects that the address is **misaligned** and creates 2 requests.

2. The data from 2 memory responses is stored:
     - Holds the most recent response (`dmem_rsp_rdata_i`) from the data memory.
     - Holds the previous memory response for use in data combination.

3.  The data from the two memory responses is combined in the Writeback state.

4. Data Extraction and Sign Extension:
   - Extract the halfword (16 bits) from the combined word.
   - Apply sign extension or zero extension.