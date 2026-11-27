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
  - **Find current working directory** by using:
    - `pwd`
  - **Update the file content** by using:
    - `sed -i '3s/old/new/' file.txt`
    
  Your task is to create a Verilog module based on the provided specifications and integrate it into an existing system using proper module instantiation and connections. At the end, please prepare a Linux patch file for me to finalize the request. 

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take)
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

I have a module named `event_scheduler` in the rtl directory that implements a programmable event scheduler for real-time systems. The original module supports dynamic event addition and cancellation by maintaining arrays of timestamps, priorities, and validity flags for up to 16 events. It increments an internal system time by a fixed step of 10 ns each clock cycle and triggers events when their scheduled time is reached. When multiple events are eligible, it selects the one with the highest priority. The module also signals an error if an event is added to an already active slot or if an attempt is made to cancel a non-existent event.

Your task is to modify the existing SystemVerilog code to enhance the functionality of the event scheduler while retaining the original interface ports. The modified module should still be named event_scheduler and remain in the same file (`rtl/event_scheduler.sv`). The specification detailing the architecture of the modified RTL is available in `docs` directory


**The modifications must include the following new features**:

## Event Modification/Rescheduling:

Add a new control input called `modify_event` and two additional inputs: `new_timestamp` and `new_priority.

When `modify_event` is asserted, the module should update the timestamp and priority for an existing event (identified by `event_id`), provided that the event is already active.

The module must assert the error signal if the event is inactive.

## Recurring Events:

Introduce two new inputs: `recurring_event` (a flag) and `recurring_interval` (a 16-bit value).

If an event is marked as recurring (i.e. recurring_event is high), then when that event is triggered, its timestamp should be automatically updated by adding the recurring_interval rather than deactivating the event.

This feature allows the scheduler to support periodic events.

## Event Logging:

Add two new outputs: `log_event_time` and `log_event_id`.

These outputs should capture the system time at which an event is triggered and the corresponding event ID.

The logging must occur in the same cycle as the event trigger.

## Additional requirements:

The modified module must retain the original interface for `clk`, `reset`, `add_event`, `cancel_event`, `event_id`, `timestamp`, and `priority_in`.

All additional functionality must be added by introducing extra inputs and outputs without altering the existing ones.

The design must continue to increment the internal `current_time` by 10 ns per cycle and use temporary arrays for atomic updates.

The error handling should remain intact: the module must assert an error if a duplicate event addition is attempted or if a modification/cancellation is attempted on a non-existent event.

The selection logic should continue to choose the highest priority event among those that are due, based on the updated time.

The module should update all temporary state and then commit the changes at the end of the clock cycle to ensure proper synchronization.

## Deliverable :
Your deliverable is the modified SystemVerilog code in the file `rtl/event_scheduler.sv` that implements these enhancements while maintaining similar timing characteristics and behavior as the original design.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
