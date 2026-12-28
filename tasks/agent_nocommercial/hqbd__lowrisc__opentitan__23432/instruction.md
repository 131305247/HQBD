## Description
During save-and-restore or context-switching use of the OpenTitan HMAC IP, software may stop one HMAC stream, save its state, and then start a different stream. In the reported flow, Stream A is stopped, Stream B is started, and after roughly 1000 bytes Stream B stops making forward progress: the message input FIFO (`MSG_FIFO`) fills and the operation eventually times out. In this failure mode, the HMAC core still behaves as if the previous context is active when the second `start` command arrives.

## Affected Function
The bug is in the HMAC IP's `hmac_core` main state machine, specifically the logic that handles a `stop` request, returns the core to an idle state, and accepts a later `start` during save-and-restore or context-switch flows.

## Expected Behavior
After software issues `stop` for an active HMAC context, the core should finish the current message block, become idle once that block's hash operation completes, and then accept a later `start` for a different context. In that situation, the new `start` must raise the internal `sha_hash_start_o` start pulse and processing of the new stream must begin so that `MSG_FIFO` continues to drain.

## Actual Behavior
If `stop` is issued near the end of a later message block while the first context is still in the inner HMAC message-processing phase, the core may fail to return to its idle state after the current block completes. A subsequent `start` for another context then does not raise `sha_hash_start_o`, so the new stream never actually begins and its `MSG_FIFO` stops draining.

## Trigger Condition
This occurs in HMAC save-and-restore or context-switching flows that stop one stream and start another while the first stream is still processing the inner part of a non-first SHA-2 message block. Reported examples include interleaving HMAC-384 and HMAC-256 streams, and the failure is reproducible in a long SHA-256/HMAC message when `stop` is asserted close to the end of a later block.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
