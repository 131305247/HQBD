From the given `apb_controller` module, identify the RTL code blocks responsible for managing the event queue used in the design to ensure the storage and processing of simultaneous events based on priority, specifically when handling an event triggered by input C. Provide only the code lines responsible for checking the conditions and updating the values responsible for the operations mentioned below.(Exclude signal initialization, procedural block declarations, or irrelevant surrounding code)

- Store the event status until it can be added to the queue.
- Add event C to the queue to be processed after other high-priority inputs have been completed.
- After completing previous high-priority transactions, identify that event C in the queue is the next to be processed.
- Deassert the latched trigger signal for the event and clear the event from the queue after it has been processed.