# harness/cvdp

- `Dockerfile.agent`: shared image for all 98 CVDP tasks
  (`nvidia/cvdp-sim:v1.0.0` plus Node/npm/curl/git).
- Task generation lives in `tools/build_tasks.py`. It parses each
  `docker-compose.yml`, keeps only open-source services, writes a sanitized
  compose, and generates `tests/run_services.sh`.

Run `scripts/build_cvdp_image.sh` before executing the tasks.
