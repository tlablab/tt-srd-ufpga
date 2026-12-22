"""Exact LEF abstract of the hardened CLB: gen_lef.py <in.gds> <LEF from Magic> <out.lef>

Magic's own abstract blocks nearly all of Metal3 and Metal4. The tile routes over the CLBs, so this one lists the real
Metal3/Metal4 shapes instead. Metal2 stays blocked, apart from windows for the power via stacks. Metal1 is not listed:
the tile does not route on it, and PDNGEN would cut the row rails, which are the CLB's own rails, around it."""
import re, sys
import klayout.db as db
GDS, MAGIC, OUT = sys.argv[1:4]
W, H = 65.28, 7.56
STACKS = ((3.84, 3.78), (55.68, 0), (55.68, 7.56))       # left edge and rail of every power via stack, see gen_floorplan.py
ly = db.Layout(); ly.read(GDS); top = ly.top_cell(); nm = lambda v: int(round(v * 1000))
reg = lambda l: db.Region(top.begin_shapes_rec(ly.layer(l, 0))).merged()
m3, m4 = reg(30), reg(50); box = db.Region(db.Box(0, 0, nm(W), nm(H)))
def rects(r): return [f"RECT {b.left/1000:g} {b.bottom/1000:g} {b.right/1000:g} {b.top/1000:g} ;" for p in r.merged().each() for b in [t.bbox() for t in p.decompose_trapezoids(db.Polygon.TD_htrapezoids)]]
L = ["VERSION 5.7 ;", 'BUSBITCHARS "[]" ;', 'DIVIDERCHAR "/" ;', "MACRO tlablab_ufpga_clb", "  CLASS BLOCK ;", "  ORIGIN 0 0 ;", "  FOREIGN tlablab_ufpga_clb 0 0 ;", f"  SIZE {W} BY {H} ;", "  SYMMETRY X Y ;"]
used3, used4 = db.Region(), db.Region(); npins = 0
for name, body in re.findall(r"^  PIN (\S+)\n(.*?)^  END \1", open(MAGIC).read(), re.M | re.S):
    head = [x for x in body.split("PORT")[0].rstrip().split("\n") if x.strip()]; L += [f"  PIN {name}", *head]
    if name in ("VPWR", "VGND"):
        # Thin strips along the rails' centre lines, under the power stripes: PDNGEN refuses supply pins with obstructions
        # all over them, and keeps a rail whole only if the pins under it, grown by the spacing rules, stay inside it
        for x, y in STACKS:
            if (y == H / 2) == (name == "VGND"): L += ["    PORT", "      LAYER Metal1 ;", f"        RECT {x-.24:g} {y-.02:g} {x+2.34:g} {y+.02:g} ;", "    END"]
    else:                                                   # a line across the CLB, a lane bar or a Metal4 line: all metal of the net on that layer
        layer, x1, y1, x2, y2 = re.search(r"LAYER (Metal[34]) ;\s+RECT (\S+) (\S+) (\S+) (\S+)", body).groups()
        m = m3 if layer == "Metal3" else m4
        r = m.interacting(db.Region(db.Box(*(nm(float(v)) for v in (x1, y1, x2, y2))))); assert r.count() == 1, name
        L += ["    PORT", f"      LAYER {layer} ;", *("        " + t for t in rects(r)), "    END"]; npins += 1
        if layer == "Metal3": used3 += r
        else: used4 += r
    L += [f"  END {name}"]
assert npins == 32, npins
win = db.Region()
for x, y in STACKS: win.insert(db.Box(nm(x - .24), nm(y - .48), nm(x + 2.34), nm(y + .48)))
for r, n in ((m3, "Metal3"), (m4, "Metal4")): assert (r & win).is_empty(), n + " in a power via window"
L += ["  OBS"]
for n, r in (("Metal2", box - win), ("Metal3", (m3 - used3) & box), ("Metal4", (m4 - used4) & box)):
    if not r.is_empty(): L += [f"    LAYER {n} ;", *("      " + x for x in rects(r))]
L += ["  END", "END tlablab_ufpga_clb", "END LIBRARY"]
open(OUT, "w").write("\n".join(L) + "\n")
