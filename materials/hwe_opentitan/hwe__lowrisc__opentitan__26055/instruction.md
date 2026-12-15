## Description
In OpenTitan's Key Manager DPE (`keymgr_dpe`) IP, an advance operation that derives the creator root key from a source slot at the Creator boot stage (`boot_stage = 0`) does not pass all intended seed material to the Keccak Message Authentication Code (KMAC) input. The Creator-stage advance message is supposed to concatenate the software binding value (`sw_binding`, 256 bits), the hardware revision seed (`revision_seed`, 256 bits), the One-Time Programmable (OTP) device identifier (256 bits), the life cycle key-manager diversification value (128 bits), two Read-Only Memory (ROM) digests (512 bits total), and the creator seed (256 bits), for 1664 bits in total. Instead, only 1152 bits are forwarded, so the leading 512 bits are truncated.

## Expected Behavior
When `keymgr_dpe` performs an advance operation from a source slot at the Creator boot stage, the KMAC message for creator root key derivation must include all 1664 bits of Creator-stage seed material in the defined order: software binding, hardware revision seed, OTP device identifier, life cycle diversification value, both ROM digests, and creator seed. The software binding and hardware revision seed must participate in the derivation and must not be dropped before the KMAC request is issued.

## Actual Behavior
The Creator-stage advance message is truncated to 1152 bits before it reaches KMAC. As a result, the software binding and hardware revision seed do not contribute to the creator root key derivation, and the KMAC request only includes the remaining OTP- and ROM-backed inputs plus the creator seed.

## Affected Function
This affects the `keymgr_dpe` Creator boot-stage advance path, specifically the logic that assembles and forwards the advance-operation message to the KMAC interface for creator root key derivation.

## Trigger Condition
The bug is triggered when `keymgr_dpe` executes an advance operation whose source slot is at the Creator boot stage (`boot_stage = 0`), which is the path that constructs the creator root key input from software binding, hardware revision seed, OTP device ID, life cycle diversification data, ROM digests, and creator seed.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
