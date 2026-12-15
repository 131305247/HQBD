Modify the existing SystemVerilog module `bus_arbiter` to introduce a **dynamic priority** feature. This feature allows the arbiter to prioritize between two requests (`req1` and `req2`) based on a control input `dynamic_priority`. This modification will enable flexible priority management when both requests are active.

#### Module IO Specifications
- **Inputs:**
  - `clk`: Clock signal (positive edge-triggered).
  - `reset`: Reset signal (active-high and synchronous) to initialize the arbiter.
  - `req1`, `req2`: Request signals for Master 1 and Master 2, respectively (active-high).
  - `dynamic_priority`: A control signal, synchronous with the clock, that determines which request receives priority when both req1 and req2 are asserted. Since it is synchronized to clk, dynamic_priority can change once per clock cycle without causing glitches in the arbitration.

- **Outputs:**
  - `grant1`: Grant signal for Master 1.
  - `grant2`: Grant signal for Master 2.

#### Functional Requirements
1. **Initial State (IDLE):** When no requests are asserted, the arbiter should remain in the `IDLE` state with `grant1` and `grant2` de-asserted.
2. **Single Request Handling:** When only one request (`req1` or `req2`) is asserted, the corresponding grant signal (`grant1` or `grant2`) should be set high, and the arbiter should remain in that state until the request is de-asserted.
3. **Simultaneous Requests:** If both requests are asserted:
   - **Priority Control**: The `dynamic_priority` input determines which request receives priority:
     - If `dynamic_priority` is high, `grant1` is asserted.
     - If `dynamic_priority` is low, `grant2` is asserted.
   - The transition to the granted request should occur on the next clock cycle.
4. **Dynamic Priority Adjustment:** If `dynamic_priority` changes while both requests are active, the arbiter should update the grants accordingly, switching to the higher-priority request on the next positive clock edge.

#### Timing and Latency Requirements
- **Latency from Request to Grant:** For any new request, there should be a one-cycle latency before the corresponding grant signal is asserted.
- **Priority Switching:** Priority changes based on `dynamic_priority` should take effect on the next positive clock edge after `dynamic_priority` changes.

#### Edge Cases
1. **Fast Priority Toggle:** If `dynamic_priority` toggles rapidly while both requests (`req1` and `req2`) are asserted, the arbiter should avoid generating simultaneous grants. Specify any limitations on how quickly `dynamic_priority` can change without risking glitches.
2. **Overlapping Requests:** If `grant1` is asserted, and `req2` becomes active while `dynamic_priority` changes to give `req2` priority, the arbiter should move to grant `req2` on the next clock cycle.
3. **Late Request Assertion:** If `grant1` is asserted and then `req2` is asserted with `dynamic_priority` favoring `req2`, the arbiter should move to grant `req2` on the next positive clock edge.
4. **Deassertion During Transition:** If a request (e.g., `req1`) is de-asserted while the arbiter transitions to grant it, ensure the arbiter returns to the `IDLE` state without asserting any grant signal.
5. **Default Case Handling:** Ensure the FSM includes a `default` case for all state transitions to avoid unspecified behavior.

#### Additional Details
- Ensure the module’s initial state (upon reset) is `IDLE`, with both `grant1` and `grant2` de-asserted.
- Use a finite state machine (FSM) to manage state transitions based on `req1`, `req2`, and `dynamic_priority`.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
