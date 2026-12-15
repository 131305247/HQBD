#!/bin/bash
sh -c "echo 'Compiling...'
       iverilog -g2012 /code/rtl/axil_ram.v /code/tb/tb_axil_ram.sv
       echo 'Executing...'
       vvp a.out"
