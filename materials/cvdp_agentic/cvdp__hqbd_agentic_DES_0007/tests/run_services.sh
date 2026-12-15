#!/bin/bash
set -u
mkdir -p /logs/verifier /code/rundir
echo 0 > /logs/verifier/reward.txt
rm -rf /src
ln -s /tests/src /src

load_env() {
  local envfile="$1"
  local line key val
  while IFS= read -r line || [ -n "$line" ]; do
    line="${line%$'\r'}"
    case "$line" in
      ''|'#'*) continue ;;
    esac
    case "$line" in
      *=*) ;;
      *) continue ;;
    esac
    key="${line%%=*}"
    val="${line#*=}"
    key="$(printf '%s' "$key" | tr -d '[:space:]')"
    case "$key" in
      ''|*[!A-Za-z0-9_]*) continue ;;
    esac
    val="${val#"${val%%[![:space:]]*}"}"
    val="${val%"${val##*[![:space:]]}"}"
    case "$val" in
      \"*\"|\'*\') val="${val:1:-1}" ;;
    esac
    export "$key=$val"
  done < "$envfile"
}

run_one() {
  local workdir="$1"
  local envfile="$2"
  local script="$3"
  cd "$workdir" || return 1
  if [ -n "$envfile" ] && [ -f "$envfile" ]; then load_env "$envfile"; fi
  bash "$script"
}

status=0
run_one "/code/rundir" "/tests/src/.env" "/tests/cmd_0.sh" || status=1
run_one "/code/rundir" "/tests/src/.env_des_enc" "/tests/cmd_1.sh" || status=1
run_one "/code/rundir" "/tests/src/.env_des_dec" "/tests/cmd_2.sh" || status=1

if [ "$status" -eq 0 ]; then
  echo 1 > /logs/verifier/reward.txt
fi
exit "$status"
