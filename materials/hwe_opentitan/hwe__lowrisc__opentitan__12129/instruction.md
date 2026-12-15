## Description
In the OpenTitan Power Manager (`pwrmgr`) IP, a transient glitch on the main power domain (`main_pd`) after the block has reached normal active operation already pushes the power manager into its reset-preparation flow, but the event is not fully reported as a fault.

## Expected Behavior
If `pwrmgr` detects an unexpected drop and recovery of the `main_pd` power-good signal while the system is active, it should enter the main-power reset-preparation sequence, assert the `pwrmgr` alert, and latch a software-readable `main_pd` glitch indication in the fault-status control/status register (CSR).

## Actual Behavior
The transient `main_pd` glitch still drives `pwrmgr` into reset preparation, but `pwrmgr` does not raise the alert for this case and does not latch a dedicated `main_pd` glitch fault indication for software.

## Affected Function
The affected logic is the OpenTitan Power Manager (`pwrmgr`) fault-reporting path for main power-domain glitches, specifically the logic that generates alerts and records fault causes when the main-power reset path is entered.

## Trigger Condition
This occurs when the `main_pd` power-good signal briefly drops and then returns after `pwrmgr` has reached its normal active state.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
