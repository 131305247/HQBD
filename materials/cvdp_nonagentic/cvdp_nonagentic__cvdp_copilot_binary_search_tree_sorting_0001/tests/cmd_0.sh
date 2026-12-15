#!/bin/bash
pytest -s -o cache_dir=/rundir/harness/.cache /src/test_runner.py -vs
