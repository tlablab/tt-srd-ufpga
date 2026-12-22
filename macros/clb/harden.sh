#!/bin/sh
# Harden the CLB macro and copy its views next to this script.
# Run from anywhere, inside the Python environment of LibreLane (same version as the GDS action, brings KLayout), with Docker.
set -e
cd "$(dirname "$0")/../.."
python macros/clb/gen_floorplan.py
if [ "$1" != "--views-only" ]; then
    python -m librelane --docker-no-tty --dockerized --pdk ihp-sg13cmos5l --run-tag clb --overwrite macros/clb/config.json
fi
final=macros/clb/runs/clb/final
for view in gds nl pnl lib spef vh; do
    rm -rf "macros/clb/$view"
    cp -r "$final/$view" "macros/clb/$view"
done
cp "$final/metrics.json" macros/clb/metrics.json
mkdir -p macros/clb/lef
python macros/clb/gen_lef.py "$final/gds/tlablab_ufpga_clb.gds" "$final/lef/tlablab_ufpga_clb.lef" macros/clb/lef/tlablab_ufpga_clb.lef
