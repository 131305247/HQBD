## Description
The OpenTitan key manager (`keymgr`) advances through the Creator, OwnerIntermediate, and Owner boot stages by sending stage-specific payloads to KMAC (Keccak Message Authentication Code) as part of key derivation. For these state transitions, the KMAC input must match the fixed payload defined for each stage; otherwise the derived stage key does not correspond to the specified boot-stage derivation.

## Expected Behavior
When `keymgr` advances state, it must construct the KMAC payload for each transition as follows. Advancing into the Creator stage (`CreatorRootKey`) must use `HardwareRevisionSecret | RomHash | HealthStateMeasurement | DeviceIdentifier | SoftwareBindingValue`. Advancing into the OwnerIntermediate stage (`OwnerIntermediateKey`) must use `CreatorSeed | SoftwareBindingValue`. Advancing into the Owner stage (`OwnerRootKey`) must use `OwnerSeed | SoftwareBindingValue`. Here `|` denotes concatenation of fixed-width fields in the defined stage order. Each advance transition must use its own stage-specific secret or seed and must not omit or substitute that block.

## Actual Behavior
The RTL does not assemble the three advance payloads according to those stage definitions. The Creator-stage payload still includes the creator flash seed, the OwnerIntermediate-stage payload does not use the creator seed, and the Owner-stage payload is built without the owner seed. As a result, the values sent to KMAC during the Creator, OwnerIntermediate, and Owner advances do not match the specified derivation inputs.

## Trigger Conditions
The bug is triggered whenever `keymgr` performs one of these normal state-advance operations with valid ROM digest, device identifier, life-cycle health-state measurement, creator seed, owner seed, and software binding inputs.

## Affected Function
The affected logic is the `keymgr` IP's KMAC advance-payload construction for the Creator, OwnerIntermediate, and Owner state transitions.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
