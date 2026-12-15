#!/bin/bash
sh -c "echo 'Compiling...'
      iverilog -g2012 /code/rtl/*.sv /code/verif/*.sv
      echo 'Executing...'
      vvp a.out"

