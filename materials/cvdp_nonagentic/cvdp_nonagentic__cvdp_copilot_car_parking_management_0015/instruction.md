Modify the RTL code for the **Car Parking Management System** to include a **Time-Based Billing System** that calculates and displays the parking fee for each exiting vehicle based on its duration in the parking lot. The purpose of this feature is to enhance the system by providing real-time billing information. This will efficiently manage entry and exit timestamps to ensure correct billing.


## **Support for Time-Based Billing:**
### Modification requirements:

- **Input Signals:**
  - `current_time`: Represents the current timestamp in seconds.
  - `current_slot`: Indicates the parking slot associated with the vehicle.
- **Output Signals:**
  - `parking_fee`: Displays the calculated parking fee for the exiting vehicle.
  - `fee_ready`: Indicates when the parking fee calculation is complete.
  
- **Parameters**
  - `PARKING_FEE_VALUE`: Specifies the hourly parking fee rate (default: 50 units per hour).
  
- Implement a dedicated function `calculate_fee` to:
  - Accept the total parked time (in seconds) and the hourly rate (in currency units) as inputs.
  - Calculate the parking fee by:
    - Dividing the total parked time by 3600 to determine the number of hours.
    - Rounding up to the next hour for partial durations.
    - Multiplying the rounded hours by the hourly rate.
    - Provide flexibility for variable rates.
 
- **Integration in FSM:**
  - Use the `calculate_fee` function in the `EXIT_PROCESSING` state to compute the fee during vehicle exit.

- **Internal Data Handling**
   - Add an internal register array `entry_time` to store the entry timestamp for each parking slot.
   - Each index in the array corresponds to a specific parking slot.
   - Clear the entry time during the vehicle exit process.

- **Entry and Exit Handling:**
  - Store the entry timestamp for each vehicle in an internal register array upon entry.
  - Clear the timestamp and process the fee during vehicle exit.
  - Retrieve the stored entry time for the vehicle using the `current_slot`.
  - Compute the fee using `calculate_fee` with the difference between `current_time` and the stored entry time.
  - Set the `fee_ready` signal to indicate that the fee calculation is complete.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
