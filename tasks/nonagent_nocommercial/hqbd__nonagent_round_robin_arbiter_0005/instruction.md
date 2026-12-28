Modify the `round_robin_arbiter` module to incorporate the following enhancements. This includes priority handling, timeout mechanisms, and improved fairness control.

---

## Changes to Functionality

### 1. Introduction of Priority Levels

- Add a new input `priority_level` **(N bits)** to assign priority to each channel:
  - `N` represents the number of channels and is configurable as a parameter.
  - **Behavior**:
    - Channels with `priority_level=1` are considered **high priority**.
    - Channels with `priority_level=0` are considered **low priority**.
  - **Purpose**:
    - Ensure high-priority channels are served first when multiple requests are active.

### 2. Timeout Mechanism

- **Timeout Counters**:
  - Add independent timeout counters for each channel:
    - `timeout_counter0` **(32 bits)** for Channel 0.
    - `timeout_counter1` **(32 bits)** for Channel 1.
    - `timeout_counter2` **(32 bits)** for Channel 2.
    - `timeout_counter3` **(32 bits)** for Channel 3.
  - **Purpose**:
    - Prevent starvation of low-priority channels by ensuring their requests are served after a specified time limit (`TIMEOUT` parameter).

#### **How Timeout Works**:
1. If a request from a channel remains ungranted for `TIMEOUT` clock cycles:
   - Temporarily elevate the channel’s priority for fairness.
   - Ensure no channel is ignored indefinitely.
2. Reset the corresponding timeout counter to `0` when a request is granted or removed.

#### **Default Behavior**:
- If `TIMEOUT` is set to a large value, high-priority requests dominate until no high-priority requests remain.

---

## Control Enhancements

### 1. Idle Signal (`idle` **(1 bit)**)

- Add a new output signal `idle`:
  - **Behavior**:
    - `idle = 1`: Indicate no active requests are pending.
    - `idle = 0`: Indicate one or more channels have active requests.
  - **Purpose**:
    - Simplify debugging and control of the arbiter in larger systems.

### 2. Grant Signal (`grant` **(N bits)**)

- Update the `grant` output to reflect the currently granted channel in one-hot encoding.

---

## Inputs and Outputs for Clarification

- **Inputs**:
  - `clk` **(1 bit)**: Clock signal.
  - `rstn` **(1 bit)**: Active-low reset signal.
  - `req` **(N bits)**: Request signal for each channel.
  - `priority_level` **(N bits)**: Priority level for each channel.

- **Outputs**:
  - `grant` **(N bits)**: One-hot encoded grant signal.
  - `idle` **(1 bit)**: Indicates whether the arbiter is idle.

---

## Examples for the Modifications

### Priority Handling with Timeout Mechanism

#### **Scenario**: Requests with priority and timeout behavior

**Inputs**:
- `req = 4'b1010` (Channels 1 and 3 request access).
- `priority_level = 4'b1000` (Channel 3 is high priority).
- `TIMEOUT = 16`.

**Operation**:
1. Grant Channel 3 first due to its higher priority.
2. Start Channel 1’s timeout counter as its request is ungranted.
3. Temporarily elevate Channel 1's priority if it is not served within `16` clock cycles and grant it access.

**Outputs**:
- Grants follow the priority and timeout behavior:
  - **Cycle 1-16**: Grant Channel 3.
  - **Cycle 17**: Temporarily prioritize Channel 1 and grant it access.

---

### Idle Signal Observation

#### **Scenario**: No active requests.

**Inputs**:
- `req = 4'b0000` (No active requests).
- `priority_level = 4'b0000`.

**Operation**:
1. Observe no active requests.
2. Set the `idle` signal to `1`.

**Outputs**:
- `idle = 1`.

---

### Timeout Handling

#### **Scenario**: Multiple low-priority requests.

**Inputs**:
- `req = 4'b0110` (Channels 1 and 2 request access).
- `priority_level = 4'b0000` (All channels are low priority).
- `TIMEOUT = 10`.

**Operation**:
1. Grant Channel 1’s request first due to round-robin order.
2. Start Channel 2’s timeout counter.
3. Temporarily elevate Channel 2’s priority if it is not granted within `10` clock cycles and serve it next.

**Outputs**:
- Serve both Channel 1 and Channel 2 within the timeout constraint.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
