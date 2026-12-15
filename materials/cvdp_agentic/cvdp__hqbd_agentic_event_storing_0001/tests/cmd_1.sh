#!/bin/bash
pytest /src/test_runner_event_storage.py -s -v -o cache_dir=/rundir/harness/.cache
