## Description
The OpenTitan Key Manager (`keymgr`) controller's pseudo-random number generator (PRNG) reseed control path does not become quiescent after the block is disabled. Once software drives the block into the terminal `Disabled` working state, the controller can keep autonomously issuing Entropy Distribution Network (EDN) reseed requests, which keeps the PRNG active and continues consuming entropy and power even though the block is no longer doing useful work.

## Expected Behavior
After `keymgr` enters the terminal `Disabled` working state, any immediately pending reseed activity may complete, but the controller must then become quiet. While the block remains in `Disabled`, it must not continue generating periodic autonomous EDN reseed requests or other controller-driven background entropy traffic.

## Actual Behavior
In the broken implementation, entering `Disabled` does not stop the background reseed path. If the design keeps running after the disable operation completes, `keymgr` continues to request reseeds periodically instead of going quiet.

## Trigger Condition
This is triggered after `keymgr` has been initialized, software issues a disable operation, and the block reaches its `Disabled` working state. If execution continues in that terminal state, the controller keeps producing periodic reseed activity instead of eventually becoming idle.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
