#!/bin/bash
sh -c "echo 'Compiling...'
       iverilog -g2012 /code/hardware/src/constants.sv /code/hardware/src/rate_limiter.sv /code/hardware/tests/tb_rate_limiter.sv
       echo 'Executing...'
       vvp a.out"
