#!/bin/bash
pytest -o cache_dir=/rundir/harness/.cache /src/test_runner.py -sv
