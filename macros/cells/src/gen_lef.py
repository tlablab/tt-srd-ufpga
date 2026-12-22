"""LEF abstract of the custom cells: pins carry all their same-layer metal, everything else is an obstruction."""
import sys, re, klayout.db as db
from gen_cells import L
import gen_spice
ly=db.Layout(); ly.read(sys.argv[1]); out=["VERSION 5.7 ;","BUSBITCHARS \"[]\" ;","DIVIDERCHAR \"/\" ;"]
reg=lambda c,k: db.Region(c.begin_shapes_rec(ly.layer(*L[k]))).merged()
def rects(r): return [f"RECT {b.left/1000:g} {b.bottom/1000:g} {b.right/1000:g} {b.top/1000:g} ;" for p in r.each() for b in [t.bbox() for t in p.decompose_trapezoids(db.Polygon.TD_htrapezoids)]]
KEEP={'tlablab_ufpga_imux4':('A0',)}; nl=gen_spice.all(); OUT={'O0','O1','Y','YB','X'}
for c in ly.top_cells():
    n=c.name; bb=db.Region(c.begin_shapes_rec(ly.layer(*L['bnd']))).bbox(); w=bb.width()/1000; h=bb.height()/1000
    out+=[f"MACRO {n}","  CLASS CORE ;","  ORIGIN 0 0 ;",f"  FOREIGN {n} 0 0 ;",f"  SIZE {w:g} BY {h:g} ;","  SYMMETRY X Y ;","  SITE CoreSite ;"]
    dev=[l.split() for l in nl[n].split('\n') if l.startswith('M')]; par=lambda d:[float(x[2:-1]) for x in d[6:8]]
    rest={k:reg(c,k) for k in('m1','m2','m3')}; pins={}
    for k in('m1','m2','m3'):
        for s in c.begin_shapes_rec(ly.layer(*L[k+'t'])):
            t=s.shape(); p=db.Region(db.Box(t.text_pos.x-1,t.text_pos.y-1,t.text_pos.x+1,t.text_pos.y+1)) if hasattr(t,'text_pos') else db.Region(db.Box(t.text.x-1,t.text.y-1,t.text.x+1,t.text.y+1))
            net=rest[k].interacting(p); assert net.count()==1,(n,t.text.string); ps=pins.setdefault(t.text.string,[]); any(a==k and (n0^net).is_empty() for a,n0 in ps) or ps.append((k,net))
    # a pin that was brought up to a higher layer is only offered there (its lower shapes become obstructions), unless listed here
    for name,ps in pins.items():
        if name not in('VDD','VSS',*KEEP.get(n,())): hi=max(k for k,_ in ps); pins[name]=[p for p in ps if p[0]==hi]
    # M3 select lines: only the ends at the cell edges are pins, or routers try a via at every step along them
    e=db.Region(db.Box(0,0,840,round(h*1000)))+db.Region(db.Box(round(w*1000)-840,0,round(w*1000),round(h*1000)))
    for name,ps in pins.items(): pins[name]=[(k,net&e if k=='m3' else net) for k,net in ps]
    for name,ps in pins.items():
        for k,net in ps: rest[k]=rest[k]-net
    for name in sorted(pins):
        pw=name in('VDD','VSS'); g=sum(par(d)[0]*par(d)[1] for d in dev if d[2]==name); df=sum(par(d)[0]*.34 for d in dev for t in(d[1],d[3]) if t==name)
        out+=[f"  PIN {name}",f"    DIRECTION {'INOUT' if pw else 'OUTPUT' if name in OUT else 'INPUT'} ;",f"    USE {'POWER' if name=='VDD' else 'GROUND' if pw else 'SIGNAL'} ;"]
        if pw: out+=["    SHAPE ABUTMENT ;"]
        elif g: out+=["    ANTENNAMODEL OXIDE1 ;",f"      ANTENNAGATEAREA {g:.4f} ;"]
        if df and not pw: out+=[f"    ANTENNADIFFAREA {df:.4f} ;"]
        out+=["    PORT"]
        for k,net in pins[name]: out+=[f"      LAYER Metal{k[1]} ;"]+["        "+r for r in rects(net)]
        out+=["    END",f"  END {name}"]
    out+=["  OBS"]
    for k in('m1','m2','m3'):
        if not rest[k].is_empty(): out+=[f"    LAYER Metal{k[1]} ;"]+["      "+r for r in rects(rest[k])]
    for k in('v1','v2'):
        r=reg(c,k)
        if not r.is_empty(): out+=[f"    LAYER Via{k[1]} ;"]+["      "+x for x in rects(r)]
    out+=["  END",f"END {n}"]
out+=["END LIBRARY"]; open(sys.argv[2],'w').write('\n'.join(out)+'\n')
