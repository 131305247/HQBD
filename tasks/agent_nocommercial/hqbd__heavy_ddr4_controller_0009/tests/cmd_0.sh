#!/bin/bash
/bin/sh -c "pytest -s -o cache_dir=/rundir/harness/.cache /src/test_runner.py -s -v --log-cli-level=INFO"
