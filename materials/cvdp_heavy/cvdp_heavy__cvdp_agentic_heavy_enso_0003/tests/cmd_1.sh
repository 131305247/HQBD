#!/bin/bash
sh -c "echo 'Compiling...'
       iverilog -g2012 /code/hardware/src/constants.sv /code/hardware/src/flow_director.sv /code/hardware/tests/tb_flow_director.sv
       echo 'Executing...'
       vvp a.out"
