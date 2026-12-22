#!/bin/sh
set -eu
base=http://127.0.0.1:8160
tries=0
until curl -fsS --max-time 2 "$base/health" 2>/dev/null | grep -qx OK; do
    tries=$((tries + 1))
    if [ "$tries" -ge 30 ]; then
        echo 'Health check failed' >&2
        exit 1
    fi
    sleep 1
done

body=$(mktemp)
trap 'rm -f "$body"' EXIT
check_score() {
    status=$(curl -sS --max-time 5 -o "$body" -w '%{http_code}' "$base/score?x=$1")
    actual=$(cat "$body")
    printf 'x=%s  HTTP=%s  expected=%s  actual=%s\n' "$1" "$status" "$2" "$actual"
    if [ "$status" != 200 ] || [ "$actual" != "$2" ]; then
        echo 'Incorrect score or HTTP status' >&2
        exit 1
    fi
}
check_score 5 49
check_score -2 -14
