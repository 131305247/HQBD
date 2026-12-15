## Description
The bug is in the OTP Controller (One-Time Programmable controller) device interface functions (DIFs) that manage runtime check locks and software-partition read locks. The DIF code confuses the configuration lock (`CHECK_REGWEN`) with the check-trigger lock (`CHECK_TRIGGER_REGWEN`), and it still handles several lock-enable bits as if writing `1` would clear them even though the current hardware contract requires write-0-to-clear behavior.

## Expected Behavior
`CHECK_REGWEN` and `CHECK_TRIGGER_REGWEN` protect different OTP Controller operations and must be checked independently. Locking `CHECK_REGWEN` should block only runtime check configuration; runtime integrity and consistency checks should remain available until `CHECK_TRIGGER_REGWEN` is locked. When software requests any of these locks, the DIF must clear the relevant enable bit by writing `0`, because those lock bits use write-0-to-clear semantics. The same rule applies to read-lock registers for software partitions. In addition, a software-partition read-lock request must respect `DIRECT_ACCESS_REGWEN`: if the direct access interface (DAI) is busy and that write-enable bit is cleared, the DIF must return `kDifUnavailable` instead of issuing the lock write.

## Actual Behavior
The DIF checks the wrong lock register before starting integrity or consistency checks, so it can treat the trigger path as locked when only configuration was locked. It also writes the wrong value when trying to clear lock-enable bits, so configuration locks or software-partition read locks may not actually take effect. For software-partition read locks, the DIF can also proceed while the DAI is busy even though the hardware interface is not writable.

## Affected Area
OTP Controller DIF lock handling for runtime check configuration, runtime integrity and consistency check triggering, and software-partition read locks.

## Trigger Conditions
This appears when software exercises the OTP lock APIs after the controller moved to write-0-to-clear register-write-enable behavior, especially when integrity or consistency checks depend on `CHECK_TRIGGER_REGWEN` while `CHECK_REGWEN` is in a different state, or when a software-partition read lock is requested while `DIRECT_ACCESS_REGWEN` is low because the DAI is busy.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
