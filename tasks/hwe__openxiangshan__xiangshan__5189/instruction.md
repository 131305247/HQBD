In XiangShan's TLB, the guest physical address (`gpaddr`) returned for an only-stage-2 translation request (`onlyS2`) is incorrect for 50-bit SV48x4 guest addresses. In this mode, `gpaddr` is expected to be exactly the same as the original request address (`vaddr`), but when the request has non-zero bits above bit 47, the returned `gpaddr` loses those upper bits and no longer matches the input address. The bug is in the TLB's only-stage-2 guest-address generation path and is triggered by an `onlyS2` translation of a 50-bit address, especially when bit 48 or bit 49 is set.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
