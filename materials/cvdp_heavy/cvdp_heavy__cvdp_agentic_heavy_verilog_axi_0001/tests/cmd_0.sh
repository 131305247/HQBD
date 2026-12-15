#!/bin/bash
bash -lc "pytest /src/test_runner.py -s -v -o cache_dir=/rundir/harness/.cache"

