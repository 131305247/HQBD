## Description
OpenTitan ROM_EXT (ROM extension) revalidates previously stored DICE (Device Identifier Composition Engine) attestation certificates in info flash pages before deciding whether they need to be regenerated. The affected logic is the X.509 serial-number validation helper in the silicon_creator certificate library that ROM_EXT uses for the UDS (Unique Device Secret), CDI_0, and CDI_1 attestation certificates. When an existing certificate encodes its serial number as a shorter ASN.1 DER (Abstract Syntax Notation One Distinguished Encoding Rules) INTEGER because the value starts with a leading zero byte, the checker can reject a certificate whose serial-number value still matches the expected attestation key identifier.

## Expected Behavior
The certificate validity check should compare the serial number by value and accept a valid ASN.1 DER INTEGER encoding even when the stored serial number is shorter than 20 bytes because leading zero bytes were omitted. In particular, if the expected serial number is a 20-byte value whose most significant byte is `0x00`, a certificate that stores the same value as a 19-byte serial number must still be treated as valid. In that case, ROM_EXT should keep the existing certificate and continue boot instead of treating the certificate as outdated.

## Actual Behavior
ROM_EXT can report an existing attestation certificate as invalid even though it matches the current attestation key material. In the reported FPGA flow, this appears as warnings that the UDS or CDI_1 certificate is not valid, followed by entry into the certificate update path and a ROM_EXT fault during the CDI_1 sequence.

## Trigger Condition
The bug is triggered when ROM_EXT re-checks an already programmed DICE attestation certificate whose serial number begins with one or more zero bytes, so the ASN.1 DER INTEGER stored in flash is shorter than the fixed 20-byte expected serial-number value. Under that condition, the serial-number validation logic misclassifies the stored certificate as invalid.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
