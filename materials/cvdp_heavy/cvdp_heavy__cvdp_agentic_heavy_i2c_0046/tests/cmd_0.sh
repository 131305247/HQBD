#!/bin/bash
sh -c "echo 'Compiling...'
       iverilog -g2012 /code/rtl/router/router_fsm.v /src/router_fsm_tb.sv;
       echo 'Executing...'
       vvp a.out"

