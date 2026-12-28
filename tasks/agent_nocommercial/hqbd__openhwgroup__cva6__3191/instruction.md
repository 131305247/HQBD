## Description
CVA6 uses a scoreboard to track in-flight instructions and to forward produced register values to younger instructions that have read-after-write (RAW) dependencies. A scoreboard entry that already carries a pending exception can still be treated as a valid forwarding source. Because exceptions from in-flight instructions are not architecturally taken until commit, a younger dependent instruction may issue and consume that result before the trap redirects execution. In user-mode faulting-access scenarios, this allows data from the faulting access to transiently influence later instructions and microarchitectural state.

## Expected Behavior
A scoreboard entry with a pending exception must not satisfy a RAW dependency for a younger instruction. If the older instruction will trap, its destination-register value must not be forwarded or considered ready. The younger dependent instruction should remain blocked until the exception is taken or until a non-exceptional producer supplies the operand.

## Actual Behavior
The scoreboard forwarding path can mark an exceptional in-flight result as available solely because the entry itself is valid. As a result, a younger instruction that reads the producer's destination register can be acknowledged and issued, and it can receive the forwarded value even though the producer will later raise an exception.

## Affected Function
The affected functionality is CVA6's scoreboard-based RAW dependency resolution and operand forwarding between older in-flight instructions and younger dependent instructions.

## Trigger Condition
The bug is triggered when an older in-flight instruction has produced a destination-register result and also has a pending exception, while a younger instruction has a RAW dependency on that destination register. This includes faulting accesses, such as a user-mode load from kernel-space memory, whose transient result is observed before the exception is committed.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
