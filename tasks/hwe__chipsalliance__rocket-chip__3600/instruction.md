In Rocket Chip's hypervisor two-stage address translation, the page-table walker (PTW) should validate the initial stage-2 guest physical address taken from the guest `vsatp` page-table base against the address-width rules implied by `hgatp.mode`. In the verified case, when that root guest physical address has non-zero upper bits above the range allowed by the active Sv39x4/Sv48x4/Sv57x4 mode, the PTW continues the walk instead of raising a guest-page fault. The affected logic is PTW validation of the stage-2 root address at the start of a virtualized translation request, and the expected behavior is to stop immediately with a guest-page fault whenever that root GPA is out of range.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
