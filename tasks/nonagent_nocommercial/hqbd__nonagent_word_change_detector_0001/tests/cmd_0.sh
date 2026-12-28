#!/bin/bash
pytest -s -o cache_dir=/code/rundir/.cache /src/test_runner.py -v
