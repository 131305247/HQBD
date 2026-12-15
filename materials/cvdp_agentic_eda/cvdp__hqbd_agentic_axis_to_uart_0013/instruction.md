You are a language model that has the following file operations available at your disposal:
  - **List files in a directory** by running one of the following commands: 
    - `ls`
    - `tree`
  - **Read files** by using:
    - `cat <filename>`
  - **Write files** by using:
    - `echo <content> > <filename>`
  - **Compile Verilog** by using `iverilog` such as:
    - `iverilog -o <output_filename>.out -g2012 <verilog_code_file> <verilog_testbench_file>`
  - **Run Simulation** by using:
    - `vvp <output_filename>.out`
  - **Update the file content** by using:
    - `sed -i '3s/old/new/' file.txt`
  - **Find current working directory** by using:
    - `pwd`

  You will be given a prompt and your task is to understand it and solve the given issue by using the commands mentioned above as needed. In the final step, you should create a Linux patch highlighting the necessary file updates to achieve the targeted goal.

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take)
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

I have a hierarchical UART design consisting of three SystemVerilog modules located in the `/code/rtl` directory:

1. **axis_to_uart_tx.sv**  
   This module converts AXI‑Stream data into a serial UART output. It supports configurable clock frequency, bit rate, word size, optional parity (none, odd, or even), and configurable stop bits. It employs a state machine (states: IDLE, START, DATA, PARITY, STOP1, STOP2) that drives the TX line accordingly.

2. **uart_rx_to_axis.sv**  
   This module converts an incoming UART serial stream into an AXI‑Stream data output. It samples the RX line using a synchronizer and implements its state machine (states: IDLE, START, DATA, PARITY, STOP1, STOP2, OUT_RDY). Based on the received data, it also computes a parity error flag.

3. **axis_to_uart.sv (Top-level module)**  
   This module instantiates the TX and RX blocks, connecting the AXI‑Stream interfaces and physical UART signals.

### Assertion Requirements

Please enhance the design by adding **SystemVerilog Assertions (SVA)** to verify functional correctness and safety across the modules. The assertions should meet the following requirements:

#### For **axis_to_uart_tx.sv**  
- **Reset and Idle Check:**  
  Assert that when the FSM is in the IDLE state, the TX output is high (idle level) and that the module asserts tready.
  
- **START State Check:**  
  Assert that one clock cycle after the FSM enters the START state, the TX signal is low (indicating a proper start bit).
  
- **DATA State Check:**  
  While in the DATA state and during the mid‑bit period (when the clock counter is not zero), assert that TX equals the current data bit from the shift register.
  
- **PARITY State Check:**  
  In the PARITY state, add an assertion to cover the parity check:  
  - When parity is disabled (PARITY_BIT == 0), the FSM must never enter the PARITY state.  
  - When parity is enabled (PARITY_BIT != 0), assert that one cycle after entering the PARITY state, TX equals the computed parity value.
  
- **STOP State Check:**  
  Assert that one cycle after entering either STOP1 or STOP2, TX is high.

#### For **uart_rx_to_axis.sv**  
- **IDLE and OUT_RDY Validity:**  
  Assert that when the FSM is in IDLE, tvalid is low; and when in OUT_RDY, tvalid is high.
  
- **Parity Checking:**  
  Once the FSM is in the PARITY state and the bit period is complete (Clk_Count_Done), wait one clock cycle and then verify that the computed parity error flag (Parity_Err) correctly reflects the comparison between the received parity bit and the computed parity for the data.
  
- **Output Acknowledgment:**  
  Assert that in the OUT_RDY state, if the downstream interface asserts tready, then the FSM should transition to IDLE.

#### For the **axis_to_uart.sv** Top Module  
- **Reset Behavior:**  
  Assert that during reset (when aresetn is low), the top-level outputs (e.g., TX and the AXI‑Stream out interface) remain at their idle values (TX high, out_tvalid low).

### Implementation Notes

- Use SVA syntax to structure your properties, for example using `property ... endproperty` blocks and assertions with `assert property(...) else $error("...")`.
- For the parity assertion in the TX block, consider splitting the check using conditional implications (or a combination of separate properties) such that:  
  - If PARITY_BIT is 0 then the assertion passes if the PARITY state is never entered, and  
  - If PARITY_BIT is nonzero then after one clock cycle in the PARITY state, TX equals Parity_Value.
- Ensure that the tests (for example, via our cocotb testbench) exercise all states of the FSM so that these assertions achieve 100% coverage.
- Do not include your complete RTL code in your submission—only the assertion additions should be provided for each module.

Please generate all the SVA properties for the TX, RX, and top modules according to these requirements.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
