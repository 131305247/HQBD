#!/bin/bash
sh -c "echo 'Compiling...'
       iverilog -g2012 /code/rtl/async_fifo.v /code/rtl/fifo_memory.v /code/rtl/read_to_write_pointer_sync.v /code/rtl/rptr_empty.v /code/rtl/wptr_full.v /code/rtl/write_to_read_pointer_sync.v /src/async_fifo_tb.sv;
       echo 'Executing...'
       vvp a.out"

