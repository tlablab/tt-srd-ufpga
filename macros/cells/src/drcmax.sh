#!/bin/bash
# drcmax.sh gds topcell : the foundry's maximal deck, density off. Files go through stdin/stdout: snap docker cannot see /tmp.
P=$HOME/.ciel/ciel/ihp-sg13/versions/e73adb4045731ddec21634146d536380057f6a26/ihp-sg13cmos5l/libs.tech/klayout/tech/drc
docker run --rm -i -v $HOME/.ciel:$HOME/.ciel:ro ghcr.io/librelane/librelane:3.1.0rc1 sh -c "mkdir -p /w && cat > /w/in.gds && \
  klayout -b -r $P/rule_decks/sg13cmos5l_maximal.drc -rd input=/w/in.gds -rd topcell=$2 -rd report=/w/r.lyrdb -rd run_mode=flat -rd no_density=true -rd threads=2 >&2 && cat /w/r.lyrdb" < $1 > $2.max.lyrdb 2> $2.max.log || tail -5 $2.max.log
python3 - $2.max.lyrdb <<'P'
import sys,collections,klayout.rdb as r
d=r.ReportDatabase(''); d.load(sys.argv[1]); c=collections.OrderedDict()
for i in d.each_item():
    n=d.category_by_id(i.category_id()).name(); c.setdefault(n,[]).append(([v.to_s()[:110] for v in i.each_value()] or [''])[0])
print(sys.argv[1],'DRC items',sum(map(len,c.values())))
for k,v in c.items(): print(' ',k,len(v),*v[:4],sep='\n      ')
P
