#!/bin/sh
# Harden the CLB macro and copy its views next to this script.
# Run from anywhere; needs LibreLane (same version as the GDS action) and Docker.
set -e
cd "$(dirname "$0")/../.."
python -m librelane --docker-no-tty --dockerized --pdk ihp-sg13cmos5l \
    --run-tag clb --overwrite macros/clb/config.json
final=macros/clb/runs/clb/final
for view in gds lef nl pnl lib spef vh; do
    rm -rf "macros/clb/$view"
    cp -r "$final/$view" "macros/clb/$view"
done
cp "$final/metrics.json" macros/clb/metrics.json
