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

  Your task is to create a Verilog module based on the provided specifications and integrate it into an existing system using proper module instantiation and connections. At the end, please prepare a Linux patch file for me to finalize the request. 

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

I have an `traffic_controller_fsm` module that controls a traffic light, located at `/rtl/traffic_light_controller.sv`.  
I want to modify the current design such that the light changes are driven by both short and long time intervals using the timer module, named `timer_module` in file `timer_module.sv` with below specification. Instantiate this timer module alongside the existing traffic-light FSM in a new top-level module, `traffic_light_controller_top` in file `traffic_light_controller_top.sv`.
The expected outcome is that short and long timing behaviors are cleanly separated into a new timer-based module, then integrated with the existing FSM in a new top-level design.

---

### **Timer Module Behavior**
- The timer module tracks two different intervals, a “short” duration and a “long” duration.  
- When a short-timer trigger becomes active, the module counts cycles until it reaches the short duration limit. At that moment, it raises a signal indicating the short interval has expired.  
- When a long-timer trigger becomes active, the module counts cycles until it reaches the long duration limit. At that moment, it raises a signal indicating the long interval has expired.  
- If neither trigger is active, both timers are idle (or reset), and no expiration indication is set.  
- When reset is asserted, all internal counters and any expired signals are cleared immediately.

---

### **Top-Level Integration**
- Connect the timer’s short and long triggers from the FSM, and feed the timer’s expiration signals back into the FSM to drive state transitions.  
- Pass the short and long duration thresholds (e.g., `SHORT_COUNT` and `LONG_COUNT`) from the top-level to the timer module.

### **TOP LEVEL IOs**
| **Port Name**             | **Direction** | **Bit Width**  | 
|---------------------------|---------------|----------------|
| `i_clk`                   | Input         | 1              |
| `i_rst_b`                 | Input         | 1              |
| `i_vehicle_sensor_input`  | Input         | 1              |
| `o_main`                  | Output        | 3              |
| `o_side`                  | Output        | 3              |

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
