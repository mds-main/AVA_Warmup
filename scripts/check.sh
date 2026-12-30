#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

# Importing the Flask app can resume a developer's saved warm-up schedule.
history=$(mktemp -d "${TMPDIR:-/tmp}/ava-check.XXXXXXXX")
trap 'rm -r -- "$history"' EXIT
export AVA_WARMUP_HISTORY_DIR="$history" AVA_WARMUP_AUTO_SCHEDULE_ENABLED=false

for version in 3.9 3.11; do
    echo "Checking Python $version"
    uv run --isolated --no-env-file --python "$version" \
        --with-requirements requirements.txt -- sh -ec '
            python -m compileall ava_warmup tests
            python -m pytest -q
        '
done
