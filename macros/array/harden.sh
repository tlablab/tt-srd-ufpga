#!/bin/sh
# Harden the CLB array and copy its views next to this script. macros/clb has to be hardened first.
# Run from anywhere, inside the Python environment of LibreLane (same version as the GDS action), with Docker.
#   harden.sh               everything
#   harden.sh --views-only  only copy the views of the last run again
set -e
cd "$(dirname "$0")/../.."
name=tlablab_ufpga_array
runs="$PWD/macros/array/runs"
image=ghcr.io/librelane/librelane:$(python -c "import importlib.metadata as m; print(m.version('librelane').replace('.dev', 'dev'))")
flow="python -m librelane --docker-no-tty --dockerized --pdk ihp-sg13cmos5l --overwrite"
if [ "$1" != "--views-only" ]; then
    # 1. netlist, placement, power grid and pins
    python macros/array/gen_array.py config
    $flow --run-tag place --to Odb.WriteVerilogHeader macros/array/config.json
    # 2. all wires, drawn by gen_array.py
    placed=$(ls -d "$runs"/place/*-odb-writeverilogheader)
    mkdir -p "$runs/wired"
    def=$(python -c "import json, sys; print(json.load(open(sys.argv[1]))['def'])" "$placed/state_out.json")
    python macros/array/gen_array.py route "$def" "$runs/wired/$name.def"
    python - "$placed/state_out.json" "$runs/wired" $name <<'PY'
import json, sys
src, out, name = sys.argv[1:]
state = json.load(open(src)); cfg = json.load(open(src.rsplit("/", 2)[0] + "/resolved.json"))
lefs = list(cfg["TECH_LEFS"].values())[:1] + cfg["CELL_LEFS"] + cfg["MACROS"]["tlablab_ufpga_clb"]["lef"]
open(out + "/load.tcl", "w").write("".join(f"read_lef {f}\n" for f in lefs) + f"read_def {out}/{name}.def\nwrite_db {out}/{name}.odb\n")
state["def"], state["odb"] = f"{out}/{name}.def", f"{out}/{name}.odb"
json.dump(state, open(out + "/state.json", "w"), indent=1)
PY
    docker run --rm -v "$HOME:$HOME" -u "$(id -u):$(id -g)" "$image" openroad -no_splash -exit "$runs/wired/load.tcl"
    # 3. extraction, timing, layout, DRC, LVS
    $flow --run-tag signoff --from Odb.RemoveRoutingObstructions --with-initial-state "$runs/wired/state.json" macros/array/config.json
fi
final="$runs/signoff/final"
for view in gds nl pnl lib spef vh; do
    rm -rf "macros/array/$view"
    cp -r "$final/$view" "macros/array/$view"
done
cp "$final/metrics.json" macros/array/metrics.json
mkdir -p macros/array/lef
python macros/array/gen_lef.py "$final/lef/$name.lef" macros/array/lef/$name.lef
