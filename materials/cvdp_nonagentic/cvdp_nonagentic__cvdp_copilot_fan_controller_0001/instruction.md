Complete the module named `fan_controller` in System Verilog. The module should meet the specifications below.

---

Design an RTL module for a fan controller with the following features:
The two important part of the fan controller is an APB interface and PWM generator based on the temperature reading. the details are given below.

 **Inputs:**
   - `clk`: System clock.
   - `reset`: Asynchronous active high reset signal to initialize the controller.

 **Outputs:**
   - `fan_pwm_out`: PWM signal for fan control.

**APB Control Signals**:  
  - `psel` (Slave Select): Indicates when the APB master selects this module for communication.  
  - `penable` (Enable Signal): Denotes the start of the access phase after the setup phase is complete.  
  - `pwrite` (Write Control): Specifies whether the operation is a write (`pwrite=1`) or read (`pwrite=0`).  

- **Addressing and Data Transfer**:  
  - `paddr` (Address Bus): An 8-bit address specifying the target register within the fan controller.  
  - `pwdata` (Write Data Bus): An 8-bit bus used to transfer data from the APB master to the fan controller during write operations.  
  - `prdata` (Read Data Bus): An 8-bit bus used to transfer data from the fan controller to the APB master during read operations.  

- **Status Signals**:  
  - `pready` (Ready Signal): Indicates that the slave is ready to complete the current transfer.  
  - `pslverr` (Slave Error): Signals an error (e.g., invalid address) if asserted (`pslverr=1`).  

### **0. Internal register details**  

| Register Name | Address | Read/Write | Description                                                                                          |
|---------------|---------|------------|------------------------------------------------------------------------------------------------------|
| TEMP_LOW      | 0x0a    | read/write | Register which holds the value of maximum temperature which is considered as low temperature         |
| TEMP_MED      | 0x0b    | read/write | Register which holds the value of maximum temperature which is considered as medium temperature      |
| TEMP_HIGH     | 0x0c    | read/write | Register which holds the value of maximum temperature which is considered as high temperature        |
| temp_adc_in   | 0x0f    | read/write | Register which holds input value from the ADC, this value corresponds to current temperature reading |


### **1. APB Interface**  
The module should implement an **AMBA APB (Advanced Peripheral Bus) protocol** to facilitate configuration and control of the fan controller. The APB interface should include the following signals:  

The APB interface must follow the **protocol state machine**:  
- **Setup Phase**: The `psel` signal is asserted, but `penable` remains deasserted. During this phase, the module should prepare for the access phase (e.g., perform address decoding).  
- **Access Phase**: Both `psel` and `penable` are asserted. The module performs the requested read or write operation during this phase and asserts `pready` to indicate completion.  

- **Read and Write Operations**:  
  - For **write operations** (`pwrite=1`):  
    - The APB master sends the data (`pwdata`) to a specific address (`paddr`).  
    - The module updates the corresponding register based on the provided address:  
      - `TEMP_LOW`, `TEMP_MED`, `TEMP_HIGH` for temperature thresholds with address as 0x0a, 0x0b, 0x0c correspondingly.  
      - `temp_adc_in` to simulate sensor data with register address space as 0x0f.  
    - If an invalid address is provided, the module asserts the error signal (`pslverr=1`).  

  - For **read operations** (`pwrite=0`):  
    - The module returns the data stored at the requested address (`paddr`) through `prdata`.  
    - It asserts `pslverr=1` for invalid addresses.  

### **2. Temperature-Based Fan Speed Control**  
- Uses `temp_adc_in` (temperature sensor data) to dynamically adjust the fan's speed based on predefined thresholds (`TEMP_LOW`, `TEMP_MED`, `TEMP_HIGH`).  
- The speed control is categorized as follows:  
  - Below `TEMP_LOW`: Low speed (25% duty cycle).  
  - Between `TEMP_LOW` and `TEMP_MED`: Medium speed (50% duty cycle).  
  - Between `TEMP_MED` and `TEMP_HIGH`: High speed (75% duty cycle).  
  - Above `TEMP_HIGH`: Full speed (100% duty cycle).  

### **3. PWM Signal Generation**  
- Generates a PWM signal (`fan_pwm_out`) for controlling the fan.  
- The duty cycle is updated dynamically based on the current temperature and thresholds.  
- The `fan_pwm_out` is generated based on the current temperature reading stored in the `temp_adc_in` register.
- Fan speed is calculated as explained in the above section **Temperature-Based Fan Speed Control**.
- for each fan speed a particular duty cycle is also assigned.
- for 25% duty cycle, the internal counter will be loaded with 64 and `fan_pwm_out` will be one for 64 clock cycle and zero for the rest of 192 clock cycle. this will keep on repeating for 25% duty cycle
- for 50% duty cycle, the internal counter will be loaded with 128 and `fan_pwm_out` will be one for 128 clock cycle and zero for the rest of 128 clock cycle. this will keep on repeating for 50% duty cycle
- for 75% duty cycle, the internal counter will be loaded with 192 and `fan_pwm_out` will be one for 192 clock cycle and zero for the rest of 64 clock cycle. this will keep on repeating for 75% duty cycle
- for 100% duty cycle, the internal counter will be loaded with 255 and `fan_pwm_out` will be one for 255 clock cycle and zero for the rest of 1 clock cycle. this will keep on repeating for 100% duty cycle

### **4. Reset Behavior**  
- On reset (`reset=1`):  
  - All registers, thresholds, and state variables are reset to their default values.  
  - Fan control output (`fan_pwm_out`) is disabled (`pwm_duty_cycle=0`).  

### **5. Error Handling and Default Behavior**  
- Invalid APB addresses during read or write operations should assert `pslverr=1`.  
- If the module is not selected (`psel=0`), all status signals (`pready`, `pslverr`) should be cleared.  

### **Expected Functionality**  
- The APB interface enables read/write access to temperature thresholds (`TEMP_LOW`, `TEMP_MED`, `TEMP_HIGH`) and simulated sensor data (`temp_adc_in`).  
- The module dynamically adjusts fan speed based on temperature readings.  
- The design must comply with the AMBA APB protocol and ensure proper state transitions between the setup and access phases."

---

## **Task: Complete the Verilog Implementation**

Using the provided specifications, complete the following Verilog template. Ensure correctness and synthesizability.  

```verilog
module fan_controller (
    input wire clk,                 // System clock
    input wire reset,               // Reset signal
    output reg fan_pwm_out,         // PWM output for fan control

    //APB signals
    input  wire         psel,       // Slave select
    input  wire         penable,    // Enable signal
    input  wire         pwrite,     // Write control
    input  wire [7:0]   paddr,      // Address bus
    input  wire [7:0]   pwdata,     // Write data bus
    output reg  [7:0]   prdata,     // Read data bus
    output reg          pready,      // Ready signal
    output reg          pslverr     // Slave error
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
