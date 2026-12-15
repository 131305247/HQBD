## Description
In OpenTitan Key Manager (`keymgr`), the control logic retains an internal working key in storage between commands. That retained working-key storage is not protected with error-correcting code (ECC). If a storage fault flips a bit in the retained working key while `keymgr` is idle, the corruption is not detected.

## Expected Behavior
The retained working-key storage in `keymgr` should be protected with ECC while the key is stored between operations. If the stored working key is corrupted, even when no new Key Manager command is running, `keymgr` must raise a fatal fault alert and transition its working state to `Invalid`.

## Actual Behavior
A bit flip in the retained working key while `keymgr` is idle can leave `keymgr` in a non-`Invalid` working state without raising a fatal fault alert.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
