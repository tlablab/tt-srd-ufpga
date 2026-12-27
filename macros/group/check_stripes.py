"""check_stripes.py <tile.def>: every power stripe of the tile has to run from bottom to top in one piece.

PDNGEN cuts stripes where a macro is in the way, and nothing in the flow reports that: the thin rails still connect all."""
import re, sys

text = open(sys.argv[1]).read()
special = text[text.index("SPECIALNETS") : text.index("END SPECIALNETS")]
whole = 0
for net in ("VGND", "VPWR"):
    body = re.search(rf"- {net} .*?;", special, re.S)[0]
    for x1, y1, x2, y2 in re.findall(r"Metal4 2100 (?:\+ SHAPE \w+ )?\( (\d+) (\d+) (?:\d+ )?\) \( (\d+|\*) (\d+) (?:\d+ )?\)", body):
        ok = int(y1) < 4000 and int(y2) > 151000
        whole += ok
        print(net, int(x1) / 1000, int(y1) / 1000, int(y2) / 1000, "" if ok else "  <-- CUT")
print("whole stripes:", whole, "of 8")
sys.exit(whole != 8)
