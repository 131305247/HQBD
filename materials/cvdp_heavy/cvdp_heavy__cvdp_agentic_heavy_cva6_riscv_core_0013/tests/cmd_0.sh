#!/bin/bash
pytest -s --log-cli-level=INFO -o cache_dir=/tmp/.cache /src/test_runner.py -v
