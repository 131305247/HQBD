Rocket currently allows configuration elaboration to succeed when both the hypervisor extension and RVE are enabled in the same core, including the no-FPU case where no other incompatibility blocks elaboration. This is an invalid ISA combination because the hypervisor extension requires the full base integer register set, while RVE uses the reduced 16-register mode. Expected behavior is that Rocket core ISA/configuration validation rejects any configuration that combines hypervisor support with RVE during elaboration instead of generating the design. The affected area is Rocket core parameter validation at configuration/elaboration time, and the trigger is enabling both hypervisor and RVE for one Rocket core.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
