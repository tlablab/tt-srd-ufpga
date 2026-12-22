#!/bin/bash
# DRC + LVS of cells.gds in the current folder, every cell in parallel. For LVS only, lut8's two VDD rails are strapped together outside the cell outline
D=$(dirname "$(readlink -f "$0")")
python3 - <<'P'
import klayout.db as db
ly=db.Layout(); ly.read('cells.gds'); c=ly.cell('tlablab_ufpga_lut8'); m=ly.layer(8,0)
for b in((-1000,-220,-600,7780),(-1000,-220,10,220),(-1000,7340,10,7780)): c.shapes(m).insert(db.Box(*b))
ly.write('cells_lvs.gds')
P
for c in tlablab_ufpga_{lut8,imux4,mux4i,omux2}; do ($D/lvs.sh cells_lvs.gds cells.cir $c; $D/drc.sh cells.gds $c; $D/drcmax.sh cells.gds $c) > $c.txt 2>&1 & done; wait; cat tlablab_ufpga_{lut8,imux4,mux4i,omux2}.txt | grep -v "^ *$"
