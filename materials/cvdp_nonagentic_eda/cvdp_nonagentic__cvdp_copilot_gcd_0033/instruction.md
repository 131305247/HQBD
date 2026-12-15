Add **SystemVerilog Assertions (SVA)** to validate the behavior of the `gcd_controlpath` module. The assertions should ensure that the module correctly handles state transitions and accurately tracks the completion of the GCD calculation.

## **RTL Design Overview**  
The Greatest Common Divisor (GCD), also known as the Greatest Common Factor (GCF) or Highest Common Factor (HCF), is the largest positive integer that divides two or more integers without leaving a remainder.

This RTL design consists of the modules `gcd_top`, `gcd_controlpath`, and `gcd_datapath` that compute the GCD of two inputs, A and B, using the Euclidean algorithm. The Euclidean algorithm calculates the GCD by iteratively replacing the larger of two numbers with the difference between the two numbers. This process is repeated, reducing the larger number each time until the two numbers become equal. At this point, the value of either number is the GCD of the original inputs. The module is designed with a finite state machine (FSM) to control the computation and a datapath to perform arithmetic operations. The result of the computation is output as soon as the calculation completes, along with a signal indicating completion.

The `gcd_controlpath` module is responsible for maintaining the FSM required to perform the GCD calculation using the Euclidean algorithm.

### **1. Key Components of the `gcd_controlpath` Module**       
- **Inputs**:
  - `clk`: Clock signal. The design is synchronized to the positive edge of this clock signal.
  - `rst`: Active high synchronous reset signal.
  - `go`: Start signal for GCD computation. Active high.
  - `equal`: Signal from the datapath indicating that `A == B`. Active high.
  - `greater_than`: Signal from the datapath indicating `A > B`. Active high.

- **Outputs**:
  - `controlpath_state [1:0]`: Current FSM state sent to the datapath to control its operations.
  - `done`: Signal indicating that the computation is complete (`A == B`). Active high.

- **FSM States**:
  - **S0 (IDLE)**: Wait for `go` to be set high. No operation until `go` is received. When `go` is received at S0 state,
     - Transition to S1: A is equal to B.
     - Transition to S2: A is greater than B.
     - Transition to S3: A is less than B.
  - **S1 (DONE)**: Set `done` to high when `A == B`. Return to `S0` after the output is provided.
     - Transition to S0.
  - **S2 (A > B)**: Control the datapath to subtract `B` from `A`.
     - Transition to S1: A_ff is equal to B_ff.
     - Stay in S2: A_ff is  greater than B_ff.
     - Transition to S3: A_ff is  less than B_ff.
  - **S3 (B > A)**: Control the datapath to subtract `A` from `B`.
     - Transition to S1: A_ff is equal to B_ff.
     - Transition in S2: A_ff is  greater than B_ff.
     - Stay to S3: A_ff is  less than B_ff.
  - **Default**: Transition to the S0 state without performing any computation.
  
### **2. Key Components of the `gcd_datapath` Module**:  
- **Inputs**:
  - `clk`: Clock signal. The design should be synchronized to the positive edge of this clock signal.
  - `rst`: Active high Synchronous reset signal.
  - `A [WIDTH-1:0]`: input value A (unsigned and non-zero).
  - `B [WIDTH-1:0]`: input value B (unsigned and non-zero).
  - `controlpath_state [1:0]`: The current state of the control path FSM.

- **Outputs**:
  - `OUT [WIDTH-1:0]`: output holding the GCD value (unsigned). The value of `OUT` is updated every time the `done` signal is asserted. 
  - `equal`: Signal indicating that `A == B`. Active high.
  - `greater_than`: Signal indicating that `A > B`. Active high.

### **3. GCD Top Module (`gcd_top`)**:
- **Inputs**:
  - `clk`: Clock signal. The design should be synchronized to the positive edge of this clock signal..
  - `rst`: Active high synchronous reset signal.
  - `A [WIDTH-1:0]`: input value A (unsigned and non-zero). 
  - `B [WIDTH-1:0]`: input value B (unsigned and non-zero).
  - `go`: Start signal to initiate GCD calculation. Active high.

- **Outputs**:
  - `OUT [WIDTH-1:0]`: output for the calculated GCD (unsigned) from `gcd_datapath`.
  - `done`: Signal that indicates when the computation is complete from `gcd_controlpath`. 
  
## **Assertion Details**  
The assertions should verify the following conditions:  
- **Correct FSM behavior:** Ensure the design performs expected FSM state transitions in `gcd_controlpath` as described above.  
- **Operations after `go`:** Ensure in the `gcd_controlpath` that initial state transitions occur only after `go` is asserted and in the `gcd_top` module, that whenever `go` is asserted, `done` eventually follows.
- **Correct completion:** Ensure that the `done` signal is asserted at the correct `gcd_controlpath` FSM state.  

## **Expected Behavior**  
If any of the assertions fail, they should generate an **error message** indicating the incorrect behavior.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
