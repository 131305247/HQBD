## Description
In CVA6, the frontend instruction queue buffers fetched instructions in per-slot instruction FIFOs and stores predicted control-flow target addresses in a separate address queue. The current behavior lets outstanding predicted targets grow to the instruction-queue capacity instead of being limited by the smaller address-queue capacity, so predicted branches observe a different effective queue depth than ordinary instruction buffering.

## Expected Behavior
The queue that tracks predicted target addresses must enforce its own capacity independently of the instruction FIFOs. In the configuration covered by this bug, no more than two predicted target addresses may be outstanding at once. After two predicted branches are already pending, the frontend must apply backpressure to any further predicted-branch packet. If another predicted-branch packet arrives before one of the earlier predicted targets has been retired, the frontend must not buffer a third outstanding target and must request replay starting from that packet's base fetch address.

## Actual Behavior
After two predicted branches are already pending, the frontend still accepts another predicted target as if the address queue had the same depth as the instruction FIFOs. Backpressure and replay therefore occur one packet too late, allowing a third outstanding predicted target to be buffered.

## Affected Function
Frontend instruction queue handling of predicted control-flow target addresses, including backpressure and replay when predicted targets are outstanding.

## Trigger Condition
Three consecutive fetch packets each contain a predicted branch, and the predicted target addresses from the earlier packets are still outstanding when the third packet is presented.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
