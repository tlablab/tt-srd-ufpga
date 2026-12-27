"""LEF abstract of the group macro for the tile: gen_lef.py <in.gds> <LEF from Magic> <out.lef>

Magic's own abstract blocks all of Metal3 and Metal4. The tile's wires go over the group, so this one lists the real shapes
on these layers instead. Metal2 is blocked, and Metal1 is not listed, as the tile does not route on it.

PDNGEN does not continue the power stripes of a macro, but cuts its own ones there. So the tile draws its stripes again,
exactly on top of the group's own ones, and also the rails at the group's lower and upper edge with their vias, but not the
rails in between. The abstract leaves room for just that: no Metal4 under the stripes, windows in Metal2 and Metal3 at these
vias, and thin supply pins on the rails there. If anything is too close, PDNGEN cuts the stripes, and no later check fails: see
check_stripes.py. And if a power via of the group were missing here, the router would cross it: see layout/check_wires.py."""
import os, re, sys

import klayout.db as db

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../layout"))
from place import CLEAR, ROW, STRIPE, STRIPES, edge_rails

GDS, MAGIC, OUT = sys.argv[1:4]
W, H = 196.32, 7 * ROW
layout = db.Layout()
layout.read(GDS)
top = layout.top_cell()
nm = lambda v: round(v * 1000)
box = lambda *v: db.Box(*map(nm, v))
whole = db.Region(box(0, 0, W, H))


def rects(region):
    for p in region.merged().each():
        for t in p.decompose_trapezoids(db.Polygon.TD_htrapezoids):
            b = t.bbox()
            yield f"RECT {b.left / 1000:g} {b.bottom / 1000:g} {b.right / 1000:g} {b.top / 1000:g} ;"


stripes, windows, supply = db.Region(), db.Region(), {"VPWR": [], "VGND": []}
for i, x in enumerate(STRIPES):
    a, b = x - STRIPE / 2, x + STRIPE / 2
    stripes.insert(box(a, -1, b, H + 1))
    for k in edge_rails(i, 7):
        y = k * ROW
        windows.insert(box(a - 0.24, y - 0.48, b + 0.24, y + 0.48))
        # Thinner than the rail: PDNGEN keeps a rail whole only if the pins under it, grown by the spacing rules, fit in it
        supply[("VPWR", "VGND")[i % 2]].append(f"RECT {a - 0.24:g} {y - 0.02:g} {b + 0.24:g} {y + 0.02:g} ;")

metal = {"Metal3": 30, "Metal4": 50}
metal = {n: db.Region(top.begin_shapes_rec(layout.layer(l, 0))).merged() for n, l in metal.items()}
metal["Metal3"] -= db.Region([box(x - STRIPE / 2, k * ROW - 0.4, x + STRIPE / 2, k * ROW + 0.4) for i, x in enumerate(STRIPES) for k in edge_rails(i, 7)])
metal["Metal4"] -= stripes
assert (metal["Metal3"] & windows).is_empty(), "Metal3 in the way of a power via"
assert (metal["Metal4"] & stripes.sized(nm(CLEAR))).is_empty(), "Metal4 too close to a power stripe"

lef = ["VERSION 5.7 ;", 'BUSBITCHARS "[]" ;', 'DIVIDERCHAR "/" ;', "MACRO tlablab_ufpga_group", "  CLASS BLOCK ;", "  ORIGIN 0 0 ;"]
lef += ["  FOREIGN tlablab_ufpga_group 0 0 ;", f"  SIZE {W} BY {H:g} ;", "  SYMMETRY X Y ;"]
used, count = {n: db.Region() for n in metal}, 0
for name, body in re.findall(r"^  PIN (\S+)\n(.*?)^  END \1", open(MAGIC).read(), re.M | re.S):
    lef += [f"  PIN {name}", *(x for x in body.split("PORT")[0].rstrip().split("\n") if x.strip())]
    if name in supply:
        for r in supply[name]:
            lef += ["    PORT", "      LAYER Metal1 ;", "        " + r, "    END"]
    else:
        # All metal of the net that is connected to the pin on the pin's layer
        layer, *at = re.search(r"LAYER (Metal[34]) ;\s+RECT (\S+) (\S+) (\S+) (\S+)", body).groups()
        shape = metal[layer].interacting(db.Region(box(*map(float, at))))
        assert shape.count() == 1, name
        used[layer] += shape
        lef += ["    PORT", f"      LAYER {layer} ;", *("        " + r for r in rects(shape)), "    END"]
        count += 1
    lef.append(f"  END {name}")
assert count == 57, count
lef += ["  OBS", "    LAYER Metal2 ;", *("      " + r for r in rects(whole - windows))]
for n in metal:
    lef += [f"    LAYER {n} ;", *("      " + r for r in rects((metal[n] - used[n]) & whole))]
lef += ["  END", "END tlablab_ufpga_group", "END LIBRARY"]
open(OUT, "w").write("\n".join(lef) + "\n")
