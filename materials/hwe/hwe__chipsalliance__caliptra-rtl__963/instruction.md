In Caliptra's KeyVault read client (`kv_read_client`), the status for a multi-beat read transaction can be overwritten by a later beat instead of preserving an earlier failure. If a KeyVault read stays active across multiple beats and one non-final beat reports a read error, a subsequent successful beat, including the final beat, can incorrectly make the overall transaction appear successful. `kv_read_client` is the block that returns KeyVault data to Caliptra hardware consumers. The expected behavior is that once any beat in a read transaction reports a KeyVault read failure, that failure remains latched for the rest of the transaction and the completed read reports failure rather than success.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
