#!/bin/sh
# Harden the tile macro (4 CLBs) and copy its views next to this script.
# Run from anywhere; needs LibreLane (same version as the GDS action) and Docker.
set -e
cd "$(dirname "$0")/../.."
python -m librelane --docker-no-tty --dockerized --pdk ihp-sg13cmos5l \
    --run-tag tile --overwrite macros/tile/config.json
final=macros/tile/runs/tile/final
for view in gds lef nl pnl lib spef vh; do
    rm -rf "macros/tile/$view"
    cp -r "$final/$view" "macros/tile/$view"
done
cp "$final/metrics.json" macros/tile/metrics.json
