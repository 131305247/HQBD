Complete the module named `soundgenerator` in Verilog. The module should meet the specifications below.

---


## Design specification:  `soundgenerator`

Develop a SystemVerilog module named `soundgenerator` to generate a configurable soundwave signal with the following features:

**Inputs:**
 - `clk`: Input clock signal with a frequency of 10 MHz.
 - `nrst`: Active-low asynchronous reset to initialize the system.
 - `start`: Signal to indicate the start of the sound generation operation.
 - `finish`: Signal to indicate the end of the operation.
 - `sond_dur_ms_i [15:0]`: Specifies the duration (in milliseconds) for which the soundwave should be generated.
 - `half_period_us_i [15:0]`: Specifies the half-period of the desired soundwave frequency in microseconds.
 
**Outputs:**
 - `soundwave_o`: The generated soundwave signal output.
 - `busy`: Indicates that the system is actively generating sound.
 - `done`: Signals that the sound generation operation is complete.

### **Internal Functionality:**

**Timing Generators:**

Use two `strob_gen` modules to generate precise timing pulses:
`TickMilli`: Generates a pulse every 1 millisecond.
`tickmicro`: Generates a pulse every 1 microsecond.

**Duration Timer:**

A counter tracks the remaining duration of sound generation based on the `sond_dur_ms_i` input.
The counter decrements on every millisecond pulse (`TickMilli`) while the system is active.
The busy signal is asserted when the duration counter is non-zero.

**Completion Detection:**

The done signal is generated when the busy signal transitions from high to low, indicating that the operation has been completed.

**Soundwave Signal Generation:**

The half-period of the soundwave is managed using a counter (`halfperiodtimer`) based on the `half_period_us_i` input.
On every tick of the microsecond pulse (`tickmicro`), the counter decrements while the system is active.
When the counter reaches zero, the signal toggles, creating a square wave with the desired frequency.
The soundwave_o output is set to the square wave (signal) only when the system is active (busy).

**Reset Behavior:**

On reset (`nrst`), all internal states are initialized, including counters and the soundwave signal.

### **Key Constraints:**
Ensure precise timing using the `strob_gen` modules for millisecond and microsecond pulses.
Efficiently manage counters to control the duration and frequency of the soundwave.
Provide clear indications of system state (`busy`) and operation completion (`done`).

### **Expected Behavior:**
When start is asserted, the module begins generating the soundwave with the specified duration and frequency.
The `soundwave_o` output produces a square wave with a frequency determined by the `half_period_us_i` input.
The busy signal is asserted during sound generation, and the done signal indicates the completion of the operation.
The system resets properly when `nrst` is deasserted.
This prompt provides a comprehensive description of the `soundgenerator` module, detailing its functionality, input/output signals, and design constraints. 



## **Design specification: `strob_gen`**

Create a Verilog module named `strob_gen` that generates a periodic strobe signal based on an input clock and configurable timing parameters. The strobe signal should adhere to the following specifications:

**Inputs:**
 - `clk`: The clock signal used to drive the timing logic.
 - `nrst`: An active-low reset signal to initialize the module.
 - `enable`: A control signal to enable or disable the strobe generation.

**Outputs:**
 - `strobe_o`: The periodic strobe output signal, which pulses high for one clock cycle at the configured interval.
Configurable Parameters:
 - `CLOCK_HZ`: The frequency of the input clock in Hz (default: 10 MHz).
 - `PERIOD_US`: The desired period of the strobe signal in microseconds (default: 100 µs).

### **Internal Functionality:**

Calculate a delay value (DELAY) based on the clock frequency (`CLOCK_HZ`) and the desired strobe period (`PERIOD_US`).

Use a counter to track clock cycles and generate the strobe signal (`strobe_o`) at the configured interval:

When the counter reaches zero, pulse the strobe signal high for one clock cycle and reload the counter with the DELAY value.
If enable is low, reset the counter to the initial delay value and suppress the strobe output.

**On reset (nrst):**

Initialize the counter to the delay value.
Set the strobe output to 0.

### **Key Constraints:**

Ensure the module is synthesized efficiently, minimizing resource usage while adhering to the timing requirements.
Expected Behavior:
When enable is high, the module generates a periodic strobe signal at the configured interval.
When enable is low or the module is reset, the strobe output remains inactive.


 ---

## **Task: Complete the Verilog Implementation**

Using the provided specifications, complete the following Verilog template. Ensure correctness and synthesizability.  

```verilog
module soundgenerator #(
	parameter  CLOCK_HZ = 10_000_000
)(
	input wire clk,                                         //input clock signal with frequency 10Mhz
	input wire nrst,                                        //active low asynchronous reset.
	
	input wire start,                                       //indicate the start of the operation.
	input wire finish,                                      //indicate the end of operation.
	input wire [15:0] sond_dur_ms_i,                        //this signal indicate for how much time the sound should be generated in millisecond.
	input wire [15:0] half_period_us_i,                     //this signal indicate the frequency of the output signal by giving the half time period required for the output soundwave_o 
	
	output wire soundwave_o,                                //output sound wave signal.
	output wire busy,                                       //indicate the system is busy.
	output wire done                                        //indicate the operation is completed.
);

//insert your code here

endmodule

module strob_gen #(
	parameter	CLOCK_HZ	= 10_000_000,
	parameter	PERIOD_US	= 100
)(
	input wire  clk,
	input wire  nrst,
	input wire  enable,
	output reg  strobe_o
);
//insert your code here

endmodule

```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
