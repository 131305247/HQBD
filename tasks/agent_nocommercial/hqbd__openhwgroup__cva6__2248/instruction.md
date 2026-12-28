## Description
The `cv64a6_mmu` CVA6 configuration advertises more Physical Memory Protection (PMP) entries than this implementation and its configuration checks support. The configuration reports 64 PMP entries, while CVA6's shared configuration validation only accepts up to 16 PMP entries for this implementation. This makes the `cv64a6_mmu` configuration internally inconsistent.

## Expected Behavior
The PMP entry count reported by the `cv64a6_mmu` configuration should match the limit supported by the implementation and by CVA6's configuration validation. If this CVA6 variant supports only 16 PMP entries, the configuration must report 16, and the standard `check_cfg` validation should accept the constructed configuration without triggering the `Cfg.NrPMPEntries <= 16` assertion.

## Actual Behavior
When a flow constructs the `cv64a6_mmu` configuration and runs the standard CVA6 configuration checks, the `Cfg.NrPMPEntries <= 16` assertion fails because the configuration advertises 64 PMP entries. The configuration is rejected during validation before execution can proceed.

## Affected Function
The bug affects the CVA6 configuration/package layer for the `cv64a6_mmu` variant, specifically the declaration of the PMP entry count and the shared configuration validation logic.

## Trigger Condition
The bug is triggered whenever the `cv64a6_mmu` configuration is instantiated and the standard configuration checks are evaluated with assertions enabled. The failure is caused by the mismatch between a declared PMP entry count of 64 and a supported/validated limit of 16.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
