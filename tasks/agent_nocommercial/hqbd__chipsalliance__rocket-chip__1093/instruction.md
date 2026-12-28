The BusErrorUnit, which provides memory-mapped status for reporting bus or ECC faults, does not elaborate correctly when Rocket Chip is configured for RV32. In an XLen=32 configuration that instantiates a BusErrorUnit, elaboration fails while building the BusErrorUnit register map because the register fields placed at one register word exceed the 32-bit word limit, so the design cannot be generated. The affected functionality is the BusErrorUnit register interface. Expected behavior is that instantiating a BusErrorUnit should elaborate successfully on both RV64 and RV32, with its register map remaining valid for a 32-bit tile.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
