Add intermediate assertions to verify that **`token_ring_fsm`** module implements a **token-passing protocol** among four nodes. The FSM ensures that only **one token** is active at a time and rotates sequentially among the nodes in a fixed order. **Assertions have to be created** to verify that the **token-passing mechanism** and **data transmission conditions** operate correctly.

### **Expected Behavior**
Each assertion should validate the **correct operation of the FSM**, including:
1. **Token Uniqueness**: Ensure that only **one active token** exists at a time.
2. **Token Passing Sequence**: Verify that the token follows the expected cyclic sequence `{4'b0001 to 4'b0010 to 4'b0100 to 4'b1000 to 4'b0001}`.
3. **State Transition Validity**: Validate that the FSM transitions correctly between `NODE0 to NODE1 to NODE2 to NODE3 to NODE0`.
4. **Data Transmission Rules**: Ensure that `data_out` updates **only** when the **current node holds the token** and `has_data_to_send` is asserted when the clock is Active high.

In the event of an assertion failure, the error message must include **debugging details** such as the **current state, token value, and `data_out`**.

---

## **RTL Specification**

### **Module Name: `token_ring_fsm`**
A finite state machine that cycles through four nodes, ensuring only one node holds an active token at a time. Each node can send data only when it has the token.

### **Parameters**
- **NODES**: Number of nodes in the token ring (default: 4).

### **Ports**

| **Port Name**      | **Direction** | **Size** | **Type** | **Description**                         |
|--------------------|---------------|----------|----------|-----------------------------------------|
| `clk`              | Input         | 1 bit    | Signal   | Posedge of Clock signal                 |
| `rst`              | Input         | 1 bit    | Signal   | Asynchronous reset signal, active high  |
| `data_in`          | Input         | 4 bits   | Data     | Data input from the node                |
| `data_out`         | Output        | 4 bits   | Data     | Data output to the next node            |
| `has_data_to_send` | Input         | 1 bit    | Control  | Indicates if the node has data to send  |
| `token_received`   | Output        | 4 bits   | Control  | Active token indicator for the nodes    |
| `token`            | Output        | 4 bits   | Control  | Current token status                    |

---

## **Assertions for `token_ring_fsm`**

1. **Token Uniqueness Assertion**  
   - Ensures that only **one active token** exists at a time.
   - Detects multiple active tokens, which would indicate a protocol violation.

2. **Token Passing Sequence Assertion**  
   - Validates that the **token follows the expected cyclic order** `{4'b0001 to 4'b0010 to 4'b0100 to 4'b1000 to 4'b0001}`.
   - Detects any invalid token assignments.

3. **State Transition Validity Assertion**  
   - Ensures that the FSM **only transitions between valid states**:  
     `{NODE0 to NODE1 to NODE2 to NODE3 to NODE0}`.
   - Catches unexpected state transitions.

4. **Data Transmission Validity Assertion**  
   - Ensures that **`data_out` is updated only when**:
     - The **current node has the token** (`token_received[current_state] == 1`).
     - `has_data_to_send` is **asserted**.
   - Detects cases where `data_out` updates incorrectly.

---

## **Assertion Reporting**
Each assertion must **generate detailed error messages** upon failure, including:
- **Simulation timestamp (`$time`)**.
- **Current state (`current_state`)**.
- **Token value (`token`)**.
- **Data output (`data_out`)**.

This will help in **debugging and root cause analysis**.

---


## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
