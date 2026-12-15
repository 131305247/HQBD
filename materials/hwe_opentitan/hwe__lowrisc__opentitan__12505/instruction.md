## Description
The affected module is the Serial Peripheral Interface (SPI) Device IP's passthrough clock-forwarding path, which drives `passthrough_req_t.sck` toward the downstream SPI flash while the SPI Device is operating in passthrough mode. In this mode, the passthrough command filter can block configured command bytes instead of forwarding them. The forwarded downstream clock is expected to honor the passthrough clock-gating condition (`passthrough_req_t.sck_gate_en` in the current design), but it does not.

## Expected Behavior
When passthrough mode is enabled and the command filter identifies the command byte as blocked, the downstream transaction should be cut off immediately. The downstream active-low chip select (`CSb`) should deassert, and the forwarded downstream serial clock (`SCK`) should remain low even if the upstream SPI host continues toggling `SCK` until it releases `CSb`.

## Actual Behavior
After a filtered passthrough command, the downstream `CSb` can deassert, but the forwarded `SCK` still mirrors the upstream SPI host's `SCK`. As a result, the downstream SPI flash continues to observe clock edges for a command that the SPI Device has already filtered out.

## Trigger Condition
This occurs in the SPI Device passthrough command-filter path when passthrough mode is enabled, the upstream SPI host sends a command whose opcode is configured to be filtered, and the upstream SPI host continues clocking after the command byte has been rejected.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
