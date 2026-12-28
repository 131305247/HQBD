# RTL Specification Document for Order Matching Engine

**Module Name:** `order_matching_engine`  
**Description:**  
This module implements an order matching engine that receives flat vectors of bid and ask orders, sorts them via dedicated sorting engines, and then determines if a match exists based on the best bid and best ask prices. It also checks that the overall operation latency is exactly 20 clock cycles.

---

## 1. Module Overview

The `order_matching_engine` is designed to:
- Receive eight bid orders and eight ask orders (packed as flat vectors).
- Trigger two separate sorting engines:
  - **Bid Sorting Engine:** Sorts bid orders in ascending order so that the highest bid is located at the highest index.
  - **Ask Sorting Engine:** Sorts ask orders in ascending order so that the lowest ask is located at index 0.
- Compare the best bid and best ask to determine if a valid match exists.
- Assert a matching valid signal and output the matched price if the best bid is greater than or equal to the best ask.
- Enforce a strict latency of 20 cycles for the sorting operation, flagging an error if the count does not match.

---

## 2. Parameter Definitions

- **PRICE_WIDTH (parameter):**  
  Specifies the width of the price field in bits.  
  **Default:** 16 bits.

---

## 3. Module Interface

### 3.1 Inputs

- **clk:**  
  System clock signal.

- **rst:**  
  Asynchronous active high reset signal.

- **start:**  
  Active high signal to initiate a new matching operation.

- **bid_orders:**  
  Flat vector representing eight bid orders.  
  **Width:** `8 * PRICE_WIDTH` bits.

- **ask_orders:**  
  Flat vector representing eight ask orders.  
  **Width:** `8 * PRICE_WIDTH` bits.

### 3.2 Outputs

- **match_valid:**  
  Asserted high when a valid match (best bid ≥ best ask) is detected.

- **matched_price:**  
  Provides the matched price.

- **done:**  
  Asserted high when the matching engine completes the matching operation.

- **latency_error:**  
  Asserted high if the total number of cycles taken for the sorting operation is not exactly 20.

---

## 4. Internal Architecture

### 4.1 Sorting Engines

Two instances of a generic `sorting_engine` are instantiated:

- **Bid Sorting Engine:**  
  - **Purpose:** Sorts the bid orders in ascending order.  
  - **Outcome:** The highest bid becomes available at element index 7 of the sorted output.
  
- **Ask Sorting Engine:**  
  - **Purpose:** Sorts the ask orders in ascending order.  
  - **Outcome:** The lowest ask is positioned at element index 0 of the sorted output.
  
Both sorting engines are triggered simultaneously by a control signal `sort_start`. Their completion is indicated by separate `bid_done` and `ask_done` signals.

### 4.2 Finite State Machine (FSM)

The matching engine is controlled by a simple three-state FSM:

- **S_IDLE:**  
  - **Function:** Waits for the `start` signal.
  - **Action:** Upon receiving `start`, asserts `sort_start` for one cycle to trigger the sorting engines and transitions to `S_WAIT_SORT`.

- **S_WAIT_SORT:**  
  - **Function:** Waits until both sorting engines complete sorting.
  - **Action:** Once `bid_done` and `ask_done` are both high, extracts the best bid and best ask prices:
    - **Best Bid:** Taken from `sorted_bid` at index 7.
    - **Best Ask:** Taken from `sorted_ask` at index 0.
  - **Transition:** Moves to `S_DONE`.

- **S_DONE:**  
  - **Function:** Evaluates the matching criteria and verifies latency.
  - **Matching Condition:**  
    - If `best_bid >= best_ask`, then a valid match occurs.
    - The `match_valid` output is asserted and `matched_price` is set to the best ask price.
  - **Latency Check:**  
    - A 6-bit latency counter is incremented during the `S_WAIT_SORT` state.
    - If the counter value is not exactly 20 at this stage, `latency_error` is asserted.
  - **Finalization:**  
    - The `done` signal is asserted.
    - The FSM then returns to `S_IDLE` for the next cycle.

### 4.3 Latency Counter

- **Purpose:**  
  The latency counter is used to measure the number of clock cycles elapsed during the sorting operation.
  
- **Operation:**  
  - It is incremented in the `S_WAIT_SORT` state.
  - On state exit or reset, it is cleared.
  - The final count is compared against the target latency (20 cycles) in the `S_DONE` state.