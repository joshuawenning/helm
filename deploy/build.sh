#!/bin/sh
# Build one Helm app into dist/. Usage: ./deploy/build.sh apps/hello hello
set -eu

scope="${1:-apps/hello}"
name="${2:-hello}"
topic="${TOPIC:-@live}"

mkdir -p dist
ship build "$scope" -t "$topic" --profile=release -o "dist/$name"
echo "built dist/$name"
echo "run with: HOST=0.0.0.0 PORT=8080 ./dist/$name"
