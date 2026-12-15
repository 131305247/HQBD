Complete the module named `mux_synch` and `nff` in System Verilog while meeting the specifications below.

---

## **Module Specification for `mux_synch`**


A **Mux Synchronizer** is a digital circuit used to synchronize a data path between two asynchronous clock domains. To synchronize the data, a control pulse is generated in the source clock domain when data becomes available at the source flop. This control pulse is then synchronized using a two-flip-flop synchronizer. The synchronized control pulse is used to sample the data on the bus in the destination domain. The data must remain stable until it is sampled in the destination clock domain. Design a Mux Synchronizer that synchronizes a data path between two asynchronous clock domains, featuring an active-low asynchronous reset, according to the given specification:


### Interface:

#### Inputs:
- **`data_in`** (8-bits, [7:0]): The signal to be synchronized, coming from a source clock(src_clk) domain.
- **`req`** (1-bit): Indicates a valid data is available at `data_in` (for synchronization operation).
- **`dst_clk`** (1-bit): The clock signal in the destination clock domain. The synchronization process is performed on the rising edge of this clock.
- **`src_clk`** (1-bit): Clock signal associated with the input data or source domain clock.
- **`nrst`**: An active-low asynchronous reset signal. When asserted, this signal resets the internal flip-flops, forcing the output to a known state that is 8'b0000_0000.
#### Output:
- **`data_out`** (8-bits, [7:0]): The output signal synchronized to the destination clock domain.

### Behavior and Data Flow:

- The MUX Synchronizer operates by first selecting the appropriate data input using a multiplexer, controlled by an enable signal from the source clock domain.
- The `req` input is initially synchronized to the destination clock (`dst_clk`) domain using a two-flop synchronizer and is passed to the multiplexer as its select line.
- Next, the output data selected by the multiplexer is synchronized to the destination clock domain. This involves capturing the data in a series of flip-flops clocked by the destination clock. The source domain should not change the input data frequently; the input data must remain stable for at least three destination domain clock cycles to complete synchronization.
- If the `nrst` signal is de-asserted, all flip-flops are reset to a known state, ensuring that `data_out` is held at a known value (typically logic low) while the reset is active.

### Key Considerations:
This method of synchronization is applicable only in scenarios where the data does not change frequently. The input data must remain stable for at least three clock cycles in the destination domain to complete the synchronization process.


## **Module Specification for `nff`**

Create a Verilog module for a 2-flop synchronizer. This module should synchronize an asynchronous signal `d_in` into the destination clock domain `dst_clk`. The output signal `syncd` should be stable and free from metastability effects caused by clock domain crossing.

Module Requirements:

### Interface:

#### Inputs:

 - `d_in`: The asynchronous signal to be synchronized.
 - `clk`: The clock signal of the local domain.
 -  `rst`: the global reset signal,  An active-low asynchronous reset signal. 
#### Output:
 - `syncd`: The synchronized signal in the clk domain.

### Behavior and Data Flow:

The design should include two flip-flops in series to minimize metastability risks. Use an always block sensitive to the positive edge of clk.

---

## **Task: Complete the Verilog Implementation**

Using the provided specifications, complete the following Verilog template. Ensure correctness and synthesizability.  

```verilog
module mux_synch (

	input [7:0] data_in,   			//asynchronous data input
	input req,                  		//indicating that data is available at the data_in input
	input dst_clk,                 		//destination clock
	input src_clk,                 		//source clock
    	input nrst,                    		//asynchronous reset 
	output reg [7:0] data_out ); 		//synchronized version of data_in to the destination clock domain


// Insert your implementation here

endmodule

module nff  (
	
	input d_in,   									//input data that needs to be synchronized to the dst_clk domain.
	input dst_clk,     								//destination domain clock.
	input rst,         								//asynchronous active-low reset
	output reg  syncd 								//synced output, which is a 2-clock-cycle delayed version of d_in.
	                   );
// Insert your implementation here


endmodule

```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
