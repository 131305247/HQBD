#!/bin/bash
sh -c "pip install aes && pytest -s -o cache_dir=/rundir/harness/.cache /src/test_runner.py -v"

