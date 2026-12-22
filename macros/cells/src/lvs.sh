#!/bin/bash
# lvs.sh gds cir cell
P=$HOME/.ciel/ciel/ihp-sg13/versions/e73adb4045731ddec21634146d536380057f6a26/ihp-sg13cmos5l/libs.tech/klayout/tech/lvs
tar c $1 $2 | docker run --rm -i -v $HOME/.ciel:$HOME/.ciel:ro ghcr.io/librelane/librelane:3.1.0rc1 sh -c "mkdir -p /w && cd /w && tar x && \
 klayout -b -r $P/sg13cmos5l.lvs -rd input=/w/$1 -rd topcell=$3 -rd schematic=/w/$2 -rd report=/w/r.lvsdb -rd run_mode=flat -rd target_netlist=/w/ext.cir -rd spice_comments=true -rd disable_tap_extraction=true 2>&1; echo ===EXT; cat /w/ext.cir" > $3.lvs.log 2>&1
echo "$3: $(grep -i -E 'netlists? (match|do)|congrat|mismatch|ERROR' $3.lvs.log | sed 's/.*: //' | sort -u | head -4 | tr '\n' ';')"
