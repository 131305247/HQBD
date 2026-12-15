#!/bin/bash
sh -c "echo 'Compiling...'
       iverilog -g2012 /code/hardware/src/constants.sv /code/hardware/src/hash_func.sv /code/hardware/tests/tb_hash_func.sv
       echo 'Executing...'
       vvp a.out"
