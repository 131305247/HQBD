## Description
The instruction-fetch protection logic in `pmp_data_if.sv` can still evaluate PMP/PMA execute permissions for a fetch that is not valid, or for a fetch that has already raised an instruction page fault during address translation. In the reported Linux boot scenario, this causes the first user-mode instruction fetch to be reported as `INSTR_ACCESS_FAULT` instead of the original `INSTR_PAGE_FAULT`.

## Expected Behavior
The instruction-fetch PMP/PMA check should only report `INSTR_ACCESS_FAULT` for a valid fetch request. An invalid fetch request must not generate a new instruction exception. If address translation has already raised `INSTR_PAGE_FAULT` for the fetch, that page fault must remain the reported exception and must not be replaced by `INSTR_ACCESS_FAULT`.

## Actual Behavior
`pmp_data_if.sv` can run the execute-permission check even when the fetch request is invalid or when the fetch already carries an `INSTR_PAGE_FAULT`. If the physical address presented to PMP/PMA at that point is stale, incomplete, or otherwise not the final translated fetch address, the check can raise `INSTR_ACCESS_FAULT` and overwrite the page-fault result.

## Affected Function
Instruction-fetch PMP/PMA execute-permission checking in `pmp_data_if.sv`.

## Trigger Condition
The bug is triggered on the instruction-fetch path when the fetch is not yet valid, or when page-table translation has already produced `INSTR_PAGE_FAULT` before a reliable physical fetch address is available. In that state, the PMP/PMA logic can evaluate a bogus fetch physical address and report the wrong trap cause.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
