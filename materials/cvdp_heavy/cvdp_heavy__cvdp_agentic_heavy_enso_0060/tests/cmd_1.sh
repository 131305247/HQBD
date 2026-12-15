#!/bin/bash
sh -c "echo 'Compiling...'
       iverilog -g2012 /code/hardware/src/constants.sv /code/hardware/src/input_comp.sv /code/hardware/tests/tb_input_comp.sv
       echo 'Executing...'
       vvp a.out"
