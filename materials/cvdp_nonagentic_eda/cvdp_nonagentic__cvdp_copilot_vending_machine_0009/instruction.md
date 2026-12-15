Can you generate SystemVerilog assertions to validate the behavior and specifications of the vending_machine module based on the design specifications provided? Below are the module details and design requirements for assertion development.

## **Interface**

### **Inputs**
- **clk:** Clock signal for timing and synchronizing state transitions, operating on the rising edge.
- **rst:** Asynchronous, active-high reset signal that resets all internal states, outputs, and accumulated values, returning the machine to the `IDLE` state.
- **item_button(1-bit):** Signal indicating that the user has pressed the button to initiate item selection (active high). This acts as a toggle signal and should only register on the rising edge.
- **item_selected (3-bits,[2:0]):** This input represents the item chosen by the user, with valid values corresponding to the four available items (valid values: `3'b001` to `3'b100`).
- **coin_input(4-bits,[3:0]):** This input represents the value of the coin inserted, with valid values of 1, 2, 5, or 10 units.
- **cancel(1-bit):** Signal allowing the user to cancel the current transaction before the item is dispensed (active high).

### **Outputs**
- **dispense_item(1-bit):** Indicates that the selected item is ready for dispensing after the required amount is met. Active high for one clock cycle when the item is being dispensed.
- **return_change(1-bit):** Signal that excess coins are being returned as change. Active high for one clock cycle when change is being returned.
- **item_price(5-bits,[4:0]):** Output displaying the price of the currently selected item.
- **change_amount(5-bits,[4:0]):** Output representing the amount of change to be returned if excess coins were inserted.
- **dispense_item_id(3-bits,[2:0]):** Output indicating the ID of the item being dispensed.
- **error(1-bit):** Indicates that an invalid operation has occurred, such as inserting coins without selecting an item or entering invalid coin values. Active high for one clock cycle during an error condition.
- **return_money(1-bit):** Indicates that all inserted money should be returned due to cancellation or an error. Active high for one clock cycle when returning money.

# Design Specifications

The vending machine operates in multiple states, handling item selection, coin validation, and dispensing items accordingly.

## Item Selection and Payment Validation:
- The user selects an item using `item_button` and `item_selected`.
- The machine validates whether a selected item is valid (3'b001 to 3'b100).
- The total amount of inserted coins is accumulated.
- If the accumulated coins meet or exceed the item's price, the machine transitions to the dispensing state.
- If an invalid item is selected (3'b000), the machine triggers an error and returns all money.
- Only valid coin values (1, 2, 5, 10) are accepted. Invalid coin values should trigger an error and return all inserted money.

## Dispensing Items and Change Handling:
- The machine dispenses an item when sufficient payment is received.
- If the inserted money exceeds the item price, the excess amount is returned as change.
- The machine resets to IDLE after completing the transaction.

## Error Handling and Cancellation:
- Pressing the cancel button at any stage should result in an error and return all inserted money.
- Any invalid operation should trigger an error and reset the system to IDLE.

# Assertion Requirements

Develop a set of SystemVerilog assertions to validate the following behaviors:

## 1. Reset Behavior:
This assertion ensures that when the reset signal (`rst`) is asserted, the vending machine initializes correctly. 

- On the rising edge of `clk`, if `rst` is high, the following conditions must be met:
  1. `current_state` must be set to IDLE.
  2. `coins_accumulated` must be cleared.
  3. `return_money` must be de-asserted.

## 2. Dispense the Correct Item Assertion:
- Ensures that the dispensed item ID matches the selected item.
- The assertion is checked one cycle (`##1`) after entering `DISPENSING_ITEM` state.
- Disabled when `rst` is high.

## 3. Dispense Only When Enough Money is Inserted:
- Ensures that the vending machine only dispenses an item if enough money has been inserted.
- If the state is `DISPENSING_ITEM`, then `coins_accumulated` must be at least equal to `item_price`.
- Disabled when `rst` is high.

## 4. Transition to IDLE After an Error:
- Ensures that after an error, the vending machine must transition to the IDLE state in the next cycle (`##1`).
- Disabled when `rst` is high.

## 5. Cancel Should Trigger Error:
- Ensures that pressing the cancel button results in an error signal being asserted in the next cycle.
- Disabled when `rst` is high.

Can you add SystemVerilog assertions to this RTL design to validate all specified behaviors? Please ensure assertions provide clear error messages for simulation failures and follow industry standards for concise, effective verification.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
