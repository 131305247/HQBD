## Description
In the top_earlgrey integration, IOC8 is the muxed I/O (MIO) pad used as TAP (Test Access Port) strap 0. TAP strap 0 is sampled during boot, and the sampled value determines whether the JTAG (Joint Test Action Group) pads remain reserved for TAP handling or stay available as general MIOs. The affected functionality is the pinmux IP reset state for the pad attributes of the MIO pad assigned to TAP strap 0.

## Expected Behavior
During reset and immediately after reset release, before software reprograms pad attributes, the pinmux pad-attribute state for the TAP strap 0 MIO pad must have its internal pull-down enabled. With that reset default, a floating or unconnected IOC8 pad is biased low and TAP strap 0 is sampled as 0 unless external hardware intentionally drives it high.

## Actual Behavior
The pinmux reset state leaves the TAP strap 0 MIO pad without its internal pull-down enabled. If IOC8 is floating or otherwise not driven low when the strap is sampled, it can be observed as 1 instead of 0. In that case, the JTAG-designated pads are not available as MIOs until the next reset, even in life cycle states that do not allow JTAG debug.

## Trigger Conditions
This occurs on Earlgrey systems when IOC8 serves as TAP strap 0, the device reaches the boot-time strap-sampling window after reset, and the pad is left floating, unconnected, or not actively driven low before software updates pad attributes.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
