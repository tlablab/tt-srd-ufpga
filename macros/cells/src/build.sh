#!/bin/bash
# Generate the custom cells and check them: layout, schematic, LEF, DRC, LVS, parasitics. With --lib also the timing models
# (thousands of SPICE runs). Works in ../runs, and only replaces the views if all checks are clean.
# Needs Docker, the PDK in ~/.ciel, python3 with the klayout package (LibreLane's venv has it), and ngspice for --lib.
set -e; S=$(dirname "$(readlink -f "$0")"); O=$S/..; W=$O/runs; N=tlablab_ufpga_cells; mkdir -p $W; cd $W
python3 $S/gen_cells.py cells.gds; python3 $S/gen_spice.py cells.cir; $S/check.sh | tee check.txt
[ "$(grep -c 'DRC items 0$' check.txt)" = 8 ] && [ "$(grep -ci 'netlists match' check.txt)" = 4 ] || { echo "not clean: views unchanged"; exit 1; }
python3 $S/gen_lef.py cells.gds cells.lef; $S/pex.sh
if [ "$1" = --lib ]; then python3 $S/char.py; cp ${N}_*.lib $O/lib/; fi
cp cells.gds $O/gds/$N.gds; cp cells.lef $O/lef/$N.lef; sed 's/^M/X/' cells.cir > $O/spice/$N.spice; cp pex.spice $O/spice/$N.pex.spice; echo "views updated"
