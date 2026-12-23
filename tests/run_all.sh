#!/usr/bin/env bash
# Runs every automated test, then builds the place file and checks it. Stops at the first failure.
set -euo pipefail
cd "$(dirname "$0")"
echo "== rules";          lune run rules.luau
echo "== server";         lune run server.luau
echo "== client, PC";     lune run client.luau
echo "== client, phone";  lune run client.luau - touch
echo "== place file"
mkdir -p ../build
rojo build ../default.project.json -o ../build/SnipingForGods.rbxl
lune run place_check.luau ../build/SnipingForGods.rbxl
echo "All checks passed."
