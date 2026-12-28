#!/bin/bash
pytest --log-cli-level=INFO -o cache_dir=/code/rundir/.cache /src/test_poly_decimator/test_runner.py -v -s
