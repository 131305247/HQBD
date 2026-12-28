#!/bin/bash
sh -c "echo 'Compiling...'
       iverilog -g2012 /code/rtl/router/router_register.v /src/router_register_tb.sv;
       echo 'Executing...'
       vvp a.out"

