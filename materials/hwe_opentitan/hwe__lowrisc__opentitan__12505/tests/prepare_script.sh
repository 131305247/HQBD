#!/bin/bash
set -e

# Stage 1: checkout base_sha in a clean workspace (+submodules)
cd /home/opentitan
git reset --hard
git clean -fdx
git checkout bb6cc576b612d859452caeaf4f851e87761fa434
git submodule update --init --recursive

# Stage 2-4: this testcase uses a direct VCS compile/sim flow and does not
# require the heavier Python/toolchain setup from the default template.
command -v vcs >/dev/null
test -f /home/opentitan/hw/ip/spi_device/rtl/spi_passthrough.sv
test -f /home/opentitan/hw/ip/spi_device/rtl/spi_device_pkg.sv
