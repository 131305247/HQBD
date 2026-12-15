## Description
In the OpenTitan OTP (One-Time Programmable) Controller, software can legally use the DAI (Direct Access Interface) to read the hardware digest location of a secret partition by writing a read command to `direct_access_cmd` and the digest address to `direct_access_address` (for example, `Secret2DigestOffset`). For secret partitions, the value returned through the DAI does not always match the digest value exposed through the corresponding Control and Status Registers (CSRs), even though that digest is also software-visible through those CSRs.

## Expected Behavior
Reading a secret partition's hardware digest through the DAI should return the same digest value that software observes through the partition's digest CSRs once the controller has re-sensed the OTP contents. In the initialization case where the digest contents are zero, both interfaces should return zero. After a hardware digest has been computed or programmed and the partition becomes read-locked, the digest must still remain readable through the DAI and must still match the CSR value.

## Actual Behavior
When the DAI reads a secret partition digest address, the returned value can differ from the digest CSRs. In the zero-digest initialization case, the digest CSRs read as zero while the DAI can return a non-zero value. There is also a locked-partition corner case where reading the hardware digest through the DAI reports an access error instead of returning the stored digest.

## Affected Function
The bug affects the OTP Controller DAI read handling for hardware digest locations of secret partitions.

## Trigger Condition
The issue is triggered by issuing a DAI read to the digest address of a secret OTP partition, such as `Secret2DigestOffset`, both before a digest has been computed or programmed and after a hardware digest has been computed or programmed and the partition is read-locked.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
