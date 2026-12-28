Identify the block of code in the car_parking_system_tb testbench that calculates and verifies the expected values for the seven-segment displays based on available spaces and car count.

- Objective: Verify the correctness of the seven-segment display outputs based on available spaces and car count.

- Test Steps:
  - Calculate the `tens` and `units` digits of `available_spaces` and `count_car` using arithmetic operations.
  - Encode these digits using the seven-segment encoding function.
  - Compare the encoded values with the system's seven-segment outputs.
  - Log detailed error messages for any mismatches, specifying the expected and actual values.

- Expected Outcome: The seven-segment display outputs match the expected encoded values of `available_spaces` and `count_car`.