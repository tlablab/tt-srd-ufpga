#!/bin/sh
# Harden the group macro and copy its views next to this script.
# Run from anywhere, inside the Python environment of LibreLane (same version as the GDS action; it brings KLayout), with Docker.
#   harden.sh               everything
#   harden.sh --views-only  only copy the views of the last run again
set -e
cd "$(dirname "$0")/../.."
dir=macros/group
name=tlablab_ufpga_group
if [ "$1" != "--views-only" ]; then
    python -m librelane --docker-no-tty --dockerized --pdk ihp-sg13cmos5l --run-tag group --overwrite $dir/config.json
fi
final=$dir/runs/group/final
for view in def gds nl pnl lib spef vh; do
    rm -rf "$dir/$view"
    cp -r "$final/$view" "$dir/$view"
done
cp "$final/metrics.json" $dir/metrics.json
mkdir -p $dir/lef
python $dir/gen_lef.py "$final/gds/$name.gds" "$final/lef/$name.lef" $dir/lef/$name.lef
