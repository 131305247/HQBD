Complete the given RTL module for the Neuromorphic Array. The `neuromorphic_array` module is a configurable digital circuit that processes input data through an array of neurons. Each neuron updates its internal state based on a control signal and outputs its stored value. The module operates synchronously with a clock signal and features an active-low reset to initialize all neurons. The final output is derived from the last neuron in the array.  

### Port Definitions  
- **ui_in (8-bit, input):** Control signal, where `ui_in[0]` determines if neurons update their state.  
- **uio_in (8-bit, input):** Input data fed into the neurons.  
- **uo_out (8-bit, output):** The processed output from the last neuron.  
- **clk (1-bit, input):** Clock signal driving the module.  
- **rst_n (1-bit, input):** Active-low reset, initializing all neuron states when low.  

### Functional Behavior  
- On reset (`rst_n = 0`), all neurons are cleared to zero.  
- On each rising clock edge:  
  - If the control signal is high (`ui_in[0] = 1`), neurons update their internal state with input data.  
  - If the control signal is low, neurons retain their previous state.  
- The last neuron's output (`neuron_outputs[NEURONS-1]`) is assigned to `uo_out`.  

### Submodule: `single_neuron_dut`  
Each neuron is an independent unit with the following behavior:  
- Stores an 8-bit internal state.  
- Updates its state with `seq_in` if the control signal is high.  
- Outputs the stored state on `seq_out`.  
- Operates on the rising edge of `clk` and resets when `rst_n` is low.  

### Hierarchy and Data Flow  
- The `neuromorphic_array` instantiates multiple `single_neuron_dut` modules.  
- Each neuron processes input independently but sequentially feeds into the next neuron.  
- The final output reflects the last neuron’s stored state, making the design suitable for neuromorphic computing applications.  


```verilog


module neuromorphic_array #(
    parameter NEURONS = 8,       // Number of neurons
    parameter INPUTS = 8,        // Number of inputs
    parameter OUTPUTS = 8         // Number of outputs
) (
    input  logic [7:0] ui_in,       // Control input
    input logic [7:0] uio_in,      // Input data
    output logic [7:0] uo_out,     // Output data
    input logic clk,                // Clock
    input logic rst_n               // Reset
);
    // Internal wires for neuron outputs
    logic [7:0] neuron_outputs [0:NEURONS-1];

    // Instantiate the neurons
    genvar i;
    generate
   // Write RTL to instantiate  single_neuron_dut according to the number of neurons 
    endgenerate

    // Combine outputs from the last neuron
    assign uo_out = neuron_outputs[NEURONS-1]; // Output from the last neuron

endmodule

module single_neuron_dut (
    input logic clk,
    input logic rst_n,
    input logic control,        // Control signal
    input logic [7:0] seq_in,   // Input sequence
    output logic [7:0] seq_out   // Output sequence
);
    // Insert local variables and logic here 
endmodule

```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
