Building the `lowrisc:ibex:ibex_simple_system` Verilator simulation fails on recent Verilator versions because warnings are treated as fatal. In the baseline, the build emits `UNUSED` warnings from `rtl/ibex_tracer_pkg.sv` and `LATCH` warnings from `shared/rtl/bus.sv`, then exits with an error instead of completing. The affected functionality is the `ibex_simple_system` Verilator build, specifically the tracer package and shared bus logic compiled for that target. The expected behavior is that this build completes successfully on those Verilator versions without fatal unused-parameter or inferred-latch warnings from those sources.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
