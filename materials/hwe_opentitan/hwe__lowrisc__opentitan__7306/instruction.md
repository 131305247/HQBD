## Description
OpenTitan's silicon_creator mask ROM stores a small table of RSA public keys for boot signature verification. Whether each built-in key may be used is controlled by the One-Time Programmable (OTP) configuration item `CREATOR_SW_CFG_KEY_IS_VALID`, which stores one byte-sized hardened boolean validity entry per key. In the current two-key configuration, only the first key is enabled in OTP.

## Affected Function
The affected functionality is the mask ROM RSA key lookup path in `sigverify_rsa_key_get()`, which selects a built-in boot verification key from a requested key ID.

## Expected Behavior
If the requested key ID matches a built-in RSA key, `sigverify_rsa_key_get()` should return that key only when the corresponding `CREATOR_SW_CFG_KEY_IS_VALID` OTP entry marks it as enabled. If the key exists in the ROM table but its OTP validity entry marks it invalid, the lookup should fail with a bad-key result and should not return the key through the output pointer.

## Actual Behavior
At the buggy revision, a built-in RSA key is accepted solely because its key ID matches an entry in the ROM table. The OTP validity setting is ignored, so a key that is disabled in `CREATOR_SW_CFG_KEY_IS_VALID` is still returned as a usable boot verification key.

## Trigger Condition
The bug appears when software requests a key ID for a key that is present in the mask ROM key table but disabled by `CREATOR_SW_CFG_KEY_IS_VALID`. In the current two-key setup, requesting the second built-in RSA key should fail because only the first key is enabled in OTP, but the buggy code still accepts the second key.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
