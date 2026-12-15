#!/bin/bash
/bin/sh -c "pytest -s -o cache_dir=/rundir/harness/.cache /src/test_runner_axi2mem.py -s -v --log-cli-level=INFO"
