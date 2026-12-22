"""LEF abstract of the array for the tile: gen_lef.py <LEF from Magic> <out.lef>

The tile's signals only connect to it at the top edge, everything else is blocked on Metal2 to Metal4. PDNGEN does not
continue a macro's power stripes, but cuts its own stripes at them. So the tile draws its grid over the array, exactly on
top of the array's own stripes, rails and vias (the two pdn_cfg.tcl agree), and the abstract leaves room for that: no
Metal4 under the stripes, windows in Metal2 and Metal3 at every crossing that has vias, and short supply pins on the rails
there, as thin as in macros/clb/gen_lef.py. Metal1 is not listed, as the tile does not route on it."""
import re, sys
from gen_array import HEIGHT, VGND, VPWR, WIDTH, NC, COLW, R, load_want, plan, port, power_vias
MAGIC, OUT = sys.argv[1:3]
src = dict(re.findall(r"^  PIN (\S+)\n(.*?)^  END \1", open(MAGIC).read(), re.M | re.S)); W, pins = plan(load_want()); vias = power_vias(W)
L = ["VERSION 5.7 ;", 'BUSBITCHARS "[]" ;', 'DIVIDERCHAR "/" ;', "MACRO tlablab_ufpga_array", "  CLASS BLOCK ;", "  ORIGIN 0 0 ;", "  FOREIGN tlablab_ufpga_array 0 0 ;", f"  SIZE {WIDTH:g} BY {HEIGHT:g} ;", "  SYMMETRY X Y ;"]
head = lambda p: [x for x in src[p].split("PORT")[0].rstrip().split("\n") if x.strip()]
rect = lambda a, b, c, d: f"RECT {R(a):g} {R(b):g} {R(c):g} {R(d):g} ;"
def port_shape(layer, *r): return ["    PORT", f"      LAYER {layer} ;", "        " + rect(*r), "    END"]
for p, x in pins.items(): L += [f"  PIN {port(p)}", *head(port(p)), *port_shape("Metal4", x - .1, HEIGHT - .72, x + .1, HEIGHT), f"  END {port(p)}"]
for p in ("VGND", "VPWR"):
    L += [f"  PIN {p}", *head(p)]
    for net, x, y, cut in vias:
        if net == p and not cut: L += port_shape("Metal1", x - .24, y - .02, x + 2.34, y + .02)
    L += [f"  END {p}"]
L += ["  OBS"]
for layer in ("Metal2", "Metal3"):
    L += [f"    LAYER {layer} ;"]; cols = sorted({(x - .24, x + 2.34) for _, x, _, _ in vias}); x = 0
    for a, b in cols:
        L += ["      " + rect(x, 0, a, HEIGHT)]; y = 0
        for wy in sorted(v[2] for v in vias if abs(v[1] - .24 - a) < .01 and not v[3]):
            if wy - .48 > y: L += ["      " + rect(a, y, b, wy - .48)]
            y = wy + .48
        if y < HEIGHT: L += ["      " + rect(a, y, b, HEIGHT)]
        x = b
    L += ["      " + rect(x, 0, WIDTH, HEIGHT)]
L += ["    LAYER Metal4 ;"]; x = 0
for a, b in sorted([(x - .1, x + .1) for x in pins.values()] + [(R(COLW * c + s), R(COLW * c + s + 2.1)) for c in range(NC) for s in (VGND, VPWR)]) + [(WIDTH + .46, 0)]:
    if a - .46 - x > .2: L += ["      " + rect(x, 0, a - .46, HEIGHT)]
    x = max(x, b + .46)
L += ["  END", "END tlablab_ufpga_array", "END LIBRARY"]
open(OUT, "w").write("\n".join(L) + "\n")
