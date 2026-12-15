## Description
The SPI Device (`spi_device`) IP's flash passthrough path does not correctly handle SPI mode 3 traffic when command filtering blocks one transaction and the next transaction is forwarded. In SPI mode 3, clock polarity (CPOL) = 1 and clock phase (CPHA) = 1, so the serial clock (SCK) is expected to idle high while chip select (CSb, active low) is de-asserted. After a filtered command, the downstream flash-facing SCK can be re-enabled too late at the transaction boundary.

## Expected Behavior
In flash passthrough mode, command filtering must not change the clock behavior seen by the downstream flash on the next forwarded transaction. After a command is filtered while CPOL = 1, the downstream SCK must return to its idle-high level while CSb is de-asserted, and the following forwarded transaction must present the complete mode-3 clock sequence, including its first falling edge.

## Actual Behavior
When a filtered command is immediately followed by a forwarded command in flash passthrough mode with CPOL = 1 and CPHA = 1, the downstream device can miss the first falling edge of SCK. This means the forwarded transaction no longer matches a valid SPI mode 3 waveform and the downstream flash can sample command or data bits at the wrong time.

## Affected Function
The affected logic is the SPI Device (`spi_device`) IP's flash passthrough path, specifically the interaction between command filtering and downstream SCK generation toward the attached flash device.

## Trigger Condition
This bug is triggered when an upstream SPI host/master uses flash passthrough mode in SPI mode 3, the command filter blocks one transaction, and the next transaction is allowed through to the downstream flash.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
