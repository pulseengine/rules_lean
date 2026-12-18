#!/usr/bin/env bash
# Checks how often shallow_fetch_mathlib fetches, per kind of failure.
set -euo pipefail
cd "$(dirname "$0")"
export PATH="$PWD/bin:$PATH"
tmp=$(mktemp -d)
# The server looks programs up on the PATH it was started with.
bazel shutdown
trap 'bazel shutdown; rm -rf "$tmp"' EXIT

check() {
  local mode="$1" want_result="$2" want_fetches="$3" want_text="$4" result=ok
  mkdir "$tmp/$mode"
  FAKE_GIT_MODE="$mode" FAKE_GIT_STATE="$tmp/$mode" \
    bazel query '@probe//:all' > "$tmp/$mode/log" 2>&1 || result=fail
  local fetches
  fetches=$(grep -c x "$tmp/$mode/fetches" || true)
  if [ "$result" != "$want_result" ] || [ "$fetches" != "$want_fetches" ] ||
     ! grep -qF "$want_text" "$tmp/$mode/log"; then
    cat "$tmp/$mode/log"
    echo "ERROR: $mode: $result after $fetches fetches, want $want_result after $want_fetches with '$want_text'"
    exit 1
  fi
  echo "PASS: $mode: $result after $fetches fetches"
}

check missing-tag fail 1 "couldn't find remote ref"
check missing-sha fail 1 "not our ref"
check unreachable fail 4 "failed on attempt 4 of 4"
check second-try ok 2 "fetch attempt 2 of 4"
