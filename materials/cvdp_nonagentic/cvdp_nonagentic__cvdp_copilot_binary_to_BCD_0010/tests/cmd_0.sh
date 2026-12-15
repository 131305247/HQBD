#!/bin/bash
pytest --log-cli-level=INFO -o cache_dir=/code/rundir/.cache -sv /src/test_runner.py
