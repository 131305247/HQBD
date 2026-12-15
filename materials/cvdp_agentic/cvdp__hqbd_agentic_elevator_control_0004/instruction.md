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

Modify the elevator control system to support overload detection and direction indicators (LEDs), while retaining its core functionality of managing multiple floors, handling call requests, and responding to emergency stops. The updated module now includes an `overload` input to simulate elevator weight overload, and additional outputs `up_led`, `down_led`, and `overload_led` to reflect current operational status.

---

### **Design Specification**

The `elevator_control_system` module is an FSM-based design that manages elevator movement across `N` floors, processes floor requests, handles emergency stops, and opens/closes doors automatically. The enhanced version now includes **overload protection** and **direction indication via LEDs**.

**New Functional Features**
1. **Overload Detection**
   - Input signal: `overload`
   - When `overload = 1`, the elevator halts in its current state and transitions to the `DOOR_OPEN` state if not already there.
   - Doors remain open during overload.
   - Elevator movement is disabled until the overload is cleared (`overload = 0`).
   - Output signal: `overload_led = 1` when overload is active.

2. **Direction LEDs**
   - `up_led = 1` when the elevator is moving up (`MOVING_UP` state).
   - `down_led = 1` when the elevator is moving down (`MOVING_DOWN` state).
   - Both LEDs are deactivated in `IDLE`, `DOOR_OPEN`, or `EMERGENCY_HALT` states.

---

### **Operational Behavior**

**State Transitions**
- **IDLE**: Waits for a request. If `overload` is active, it transitions directly to `DOOR_OPEN`.
- **MOVING_UP / MOVING_DOWN**: Moves floor-by-floor based on pending requests. Transitions to `DOOR_OPEN` when a requested floor is reached.
- **DOOR_OPEN**: Keeps doors open for a predefined duration. If `overload = 1`, the doors remain open indefinitely until the overload clears.
- **EMERGENCY_HALT**: Activated by `emergency_stop`. Resumes to IDLE once the signal is deactivated.

**Priority Logic**
- Requests are served based on current direction:
  - Upward requests take priority when going up.
  - Downward requests take priority when descending.
- If no request remains in the current direction, the system returns to IDLE.

---

### **Example Scenarios**

**Example 1: Overload During Movement**
- **Input**:
  - Current floor: 5, Requested floor: 2
  - `overload` = 1 triggered while elevator is moving down
- **Expected Behavior**:
  - Elevator halts immediately
  - Door opens and stays open
  - `overload_led` = 1
  - After clearing overload, elevator resumes to floor 2

**Example 2: Direction LED Behavior**
- **Input**:
  - Request floor 3 from ground floor
- **Expected Behavior**:
  - `up_led` = 1 while elevator ascends
  - `down_led` = 0
  - Once door opens, both LEDs turn off

**Example 3: Overload While Idle**
- **Input**:
  - No active requests, `overload = 1`
- **Expected Behavior**:
  - Elevator stays in `DOOR_OPEN` state
  - `overload_led` = 1
  - No movement until overload clears

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
