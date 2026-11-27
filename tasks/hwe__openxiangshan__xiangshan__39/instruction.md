Observed behavior: In the backend IssueQueue, which holds ready micro-ops before they are issued, an entry that should be flushed by a non-exception branch redirect can still remain selected and appear on the dequeue interface on the next cycle. Expected behavior: Once a redirect invalidates an IssueQueue entry, that entry must stop participating in selection immediately and must not be presented for dequeue after the redirect. Affected function: redirect handling and selected-entry/dequeue state in the backend IssueQueue. Trigger condition: a ready IssueQueue entry has a branch mask that matches an incoming non-exception redirect, and the redirect arrives in the same cycle that the queue is selecting an instruction to issue.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
