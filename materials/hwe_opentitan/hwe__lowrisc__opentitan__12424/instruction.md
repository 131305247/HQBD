## Description
In OpenTitan, the silicon_creator boot firmware initializes the SPI Device peripheral's JEDEC device-identification register in `spi_device_init()`. The Life Cycle Controller (LC_CTRL) provides the hardware revision as separate chip-generation and chip-revision values, and that revision information is intended to populate the SPI Device JEDEC ID used for bootstrap and reporting.

## Expected Behavior
After `spi_device_init()` completes, the SPI Device JEDEC ID register must encode the current LC_CTRL hardware revision in its `CHIP_GEN` and `CHIP_REV` fields. Because those JEDEC fields are narrower than the LC_CTRL hardware-revision fields, each JEDEC field should contain the least-significant bits of the corresponding LC_CTRL value that fit in the field.

## Actual Behavior
`spi_device_init()` leaves the JEDEC `CHIP_GEN` and `CHIP_REV` fields at zero instead of deriving them from LC_CTRL. When LC_CTRL reports non-zero hardware-revision bits, software that reads the SPI Device JEDEC ID register sees revision fields that do not match the device's hardware revision.

## Affected Module
This bug affects the silicon_creator SPI Device initialization path, specifically the JEDEC ID setup for the SPI Device peripheral and its interaction with the Life Cycle Controller (LC_CTRL) hardware-revision register.

## Trigger Condition
The mismatch is observable whenever `spi_device_init()` runs on hardware or simulation where the LC_CTRL hardware revision contains non-zero bits within the width of the JEDEC `CHIP_GEN` or `CHIP_REV` fields. Reading the SPI Device JEDEC ID register after initialization then returns zero in one or both revision fields instead of the truncated LC_CTRL hardware revision.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
