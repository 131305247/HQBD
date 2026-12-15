OpenTitan's AES Device Interface Function (DIF) incorrectly translates a `dif_aes_transaction_t` into the shadowed AES control register (`AES_CTRL_SHADOWED`). The affected functionality is the AES DIF transaction setup path that programs the AES control fields before a transaction starts.

The expected behavior is that the control register fields are derived directly and independently from the transaction description. In particular, the MODE field must come from `transaction.mode`, and the OPERATION field must come from `transaction.operation`. A request for Cipher Block Chaining (CBC) decryption must therefore program CBC in the MODE field and decryption in the OPERATION field. Software must be able to request non-Electronic Codebook (non-ECB) modes through the transaction itself rather than through a separate mode-selection path.

The observed behavior is that these control fields are mixed up when the AES DIF prepares the register value. The transaction's `mode` is not used correctly to drive the MODE field, and the OPERATION field can be chosen using the wrong transaction field. As a result, the value written to `AES_CTRL_SHADOWED` can differ from the requested transaction, so non-ECB requests and decrypt requests can be configured incorrectly.

This bug is triggered when software starts an AES transaction through the AES DIF and relies on the transaction structure as the source of truth for configuration. A concrete failing case is a CBC decryption request: after the DIF programs `AES_CTRL_SHADOWED`, the MODE and OPERATION fields may not match the CBC-decrypt transaction that software requested.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
