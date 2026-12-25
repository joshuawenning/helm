#!/bin/sh
# Run a built Helm binary. Usage: ./deploy/run.sh dist/hello
set -eu

bin="${1:-dist/hello}"
export HOST="${HOST:-0.0.0.0}"
export PORT="${PORT:-8080}"
exec "$bin"
