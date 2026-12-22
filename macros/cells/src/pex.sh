#!/bin/bash
# parasitic (C) extraction of every custom cell with Magic; output pex.spice
P=$HOME/.ciel/ciel/ihp-sg13/versions/e73adb4045731ddec21634146d536380057f6a26/ihp-sg13cmos5l/libs.tech/magic
cat > pex.tcl <<'T'
gds read in.gds
foreach c {tlablab_ufpga_lut8 tlablab_ufpga_imux4 tlablab_ufpga_mux4i tlablab_ufpga_omux2} {
  load $c
  select top cell
  extract do local
  extract all
  ext2spice lvs
  ext2spice subcircuit top on
  ext2spice cthresh 0
  ext2spice -o $c.spice $c
}
quit -noprompt
T
tar c pex.tcl cells.gds | docker run --rm -i -v $HOME/.ciel:$HOME/.ciel:ro ghcr.io/librelane/librelane:3.1.0rc1 sh -c "mkdir -p /w && cd /w && tar x && mv cells.gds in.gds && \
  magic -dnull -noconsole -rcfile $P/ihp-sg13cmos5l.magicrc pex.tcl >&2 </dev/null; cat tlablab_*.spice" > pex.spice 2> pex.log
grep -c . pex.spice; grep -i -E '^\.subckt' pex.spice
# lut8 has two VDD rails that only join in the power grid: one supply here
python3 - <<'P'
import re
t=open('pex.spice').read().replace('\n+',' ')
def fix(m):
    n,p=m.group(1),m.group(2).split(); q=list(dict.fromkeys('VDD' if x.startswith('VDD_uq') else x for x in p)); return f'.subckt {n} '+' '.join(q)
t=re.sub(r'VDD_uq\d+','VDD',t); t=re.sub(r'^\.subckt (\S+) (.*)$',fix,t,flags=re.M); open('pex.spice','w').write(t)
P
