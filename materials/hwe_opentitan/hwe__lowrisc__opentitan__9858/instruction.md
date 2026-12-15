## Description
The OpenTitan SPI_HOST IP does not reliably stay electrically idle after reset. With default reset values and before any software configuration, the block may assert external output-enable signals and begin affecting the SPI bus immediately after reset release. In systems where the SPI bus is shared with another controller or external programmer, this can create contention at power-up.

## Expected Behavior
Immediately after reset, and before software explicitly enables SPI_HOST output driving, the external output-enable signals for the SPI clock (SCK), chip-select (CSB), and serial-data (SD) pins must all remain deasserted. The IP should therefore leave its SPI pins in a high-impedance (tri-stated) state by default and have no electrical effect on the bus.

## Actual Behavior
After reset release with default settings, SPI_HOST is not guaranteed to keep all of its external drivers disabled. Its output-enable path can become active before software has enabled bus driving, so the IP may drive the bus at power-up instead of remaining tri-stated.

## Affected Function
The bug affects the SPI_HOST IP's reset-time external output-enable control for the SCK, CSB, and SD pins.

## Trigger Condition
The problem is triggered when SPI_HOST exits reset with default register values and no software writes have yet been made to enable or configure external bus driving.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
