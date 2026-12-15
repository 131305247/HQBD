## Description
A bug exists in the OpenTitan Flash Controller host read path, specifically the `flash_phy_rd` logic that serves host reads for the two flash banks after the descrambling resources were shared between banks. The read pipeline can behave as if the shared descrambling mask-calculation path is always available immediately, even when an earlier read is still waiting for arbitration on that shared resource.

## Expected Behavior
If a host read requires descrambling and is still waiting for the shared mask-calculation result, the Flash Controller must preserve that read's state and must not let a later host read overtake it or overwrite the state needed to complete it. Every accepted host read must produce exactly one corresponding response, in order, with the correct returned data and correct error signaling. In particular, a host read that encounters a double-bit Error-Correcting Code (ECC) fault must still return exactly one errored response rather than being dropped, duplicated, or matched with the wrong read.

## Actual Behavior
When concurrent read traffic causes both flash banks to contend for the shared descrambling resource, a later host read can advance while an earlier descrambling read is still waiting for arbitration. This can lose or misattribute one of the read transactions. The failure is observable as a missing host read response, a response associated with the wrong read, or incorrect host-side error reporting in read-only double-bit ECC scenarios.

## Trigger Condition
This occurs after the two-bank descrambler-sharing change when back-to-back host reads require descrambling and contention on the shared descrambling resource delays one of them.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
