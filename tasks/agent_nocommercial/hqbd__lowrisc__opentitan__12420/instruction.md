## Description
OpenTitan's SPI Device hardware block can act as an SPI flash target. In the `silicon_creator` boot firmware initialization path, `spi_device_init()` does not enable hardware handling of the standard SPI flash Write Enable (WREN, 0x06) and Write Disable (WRDI, 0x04) commands. That leaves this initialization path without the expected hardware-managed write-enable latch behavior.

## Expected Behavior
After `spi_device_init()` configures the SPI Device for flash-style operation, WREN must be recognized in hardware and set the write enable latch (WEL) bit in the status register, while WRDI must be recognized in hardware and clear the same WEL bit. An external SPI host that issues Read Status (0x05) after WREN should observe WEL asserted, and the same status read after WRDI should observe WEL deasserted, without requiring software handling of those commands.

## Actual Behavior
With the current `spi_device_init()` configuration, WREN and WRDI are not enabled as hardware-handled flash commands for this boot-firmware path. As a result, an external SPI host cannot rely on the normal WREN -> Read Status -> WRDI -> Read Status sequence to drive the WEL bit through the expected set and clear transitions.

## Affected Module
The affected area is the `silicon_creator` boot firmware's SPI Device initialization path, specifically the SPI Device flash-command configuration performed by `spi_device_init()`.

## Trigger Condition
The bug is triggered when the SPI Device has been initialized by `spi_device_init()` for flash-style operation and an external SPI host sends WREN or WRDI, then reads status to check the WEL state.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
