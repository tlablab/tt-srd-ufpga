"""check_wires.py RUN: compare all metal in the finished layout of the tile with the netlist, also inside the groups.

LVS of the tile treats the groups as black boxes, so it would miss a wire of the tile that touches one inside a group. This
flattens the layout, finds out what is connected through Metal1 to Metal4, and looks at the pins of every standard cell: those
of one net have to be connected, and those of different nets must not be. RUN is the folder of a finished LibreLane run of the
tile. Runs in the Python environment of LibreLane, which brings KLayout."""
import collections, glob, json, os, re, sys

import klayout.db as db

RUN = sys.argv[1]
HERE = os.path.dirname(os.path.abspath(__file__))
one = lambda pattern: glob.glob(pattern)[0]
resolved = json.load(open(f"{RUN}/resolved.json"))


def read_lef(path):
    cells, cell, pin, layer = {}, None, None, None
    for line in open(path):
        w = line.split()
        if not w:
            continue
        if w[0] == "MACRO":
            cell = cells[w[1]] = {"pins": {}}
        elif cell and w[0] == "SIZE":
            cell["size"] = float(w[1]), float(w[3])
        elif cell and w[0] == "PIN":
            pin = cell["pins"].setdefault(w[1], [])
        elif cell and w[0] == "OBS" or w[0] == "END" and len(w) > 1:
            pin = None
        elif w[0] == "LAYER":
            layer = w[1]
        elif w[0] == "RECT" and pin is not None and layer == "Metal1":
            pin.append([float(x) for x in w[1:5]])
    return cells


def read_def(path):
    text = open(path).read()
    part = lambda name: re.split(r"^\s*- ", re.search(rf"^{name} \d+ ;\n(.*?)^END {name}", text, re.S | re.M)[1], flags=re.M)[1:]
    cells = {}
    for item in part("COMPONENTS"):
        name, kind = item.split()[:2]
        x, y, o = re.search(r"(?:PLACED|FIXED) \( (-?\d+) (-?\d+) \) (\w+)", item).groups()
        cells[name.replace("\\", "")] = kind, int(x) / 1000, int(y) / 1000, o
    nets = {i.split()[0].replace("\\", ""): re.findall(r"\( (\S+) (\S+) \)", i.split("+")[0].replace("\\", "")) for i in part("NETS")}
    return cells, nets


def place(x, y, w, h, at):
    """Where point x, y of a cell of size w, h is, if the cell is at `at`."""
    x0, y0, o = at
    return x0 + (w - x if o in ("S", "FN") else x), y0 + (h - y if o in ("S", "FS") else y)


std = read_lef(resolved["CELL_LEFS"][0])
size = {t: c["size"] for t, c in std.items()}
gw, gh = size["tlablab_ufpga_group"] = read_lef(f"{HERE}/../macros/group/lef/tlablab_ufpga_group.lef")["tlablab_ufpga_group"]["size"]
tile_cells, tile_nets = read_def(one(f"{RUN}/final/def/*.def"))
group_cells, group_nets = read_def(f"{HERE}/../macros/group/def/tlablab_ufpga_group.def")

want = collections.defaultdict(list)  # net -> pins of standard cells
points = {}
flip = {"N": "FS", "FS": "N", "S": "FN", "FN": "S"}


def add(cell, kind, at):
    for pin, rects in std[kind]["pins"].items():
        points[cell, pin] = [place((a + c) / 2, (b + d) / 2, *size[kind], at) for a, b, c, d in rects]
    want["VPWR"].append((cell, "VDD"))
    want["VGND"].append((cell, "VSS"))


groups = {n: c[1:] for n, c in tile_cells.items() if c[0] == "tlablab_ufpga_group"}
assert len(groups) == 5
outer = {}  # pin of a group -> net of the tile
for net, pins in tile_nets.items():
    for i, p in pins:
        if i in groups:
            outer[i, p] = net
        elif i != "PIN":
            want[net].append((i, p))
for n, (kind, *at) in tile_cells.items():
    if n not in groups:
        add(n, kind, at)
for g, at in groups.items():
    for n, (kind, x, y, o) in group_cells.items():
        w, h = size[kind]
        assert at[2] in ("N", "FS")
        if at[2] == "FS":
            y, o = gh - y - h, flip[o]
        add(f"{g}/{n}", kind, (at[0] + x, at[1] + y, o))
    for net, pins in group_nets.items():
        ports = [p for i, p in pins if i == "PIN"]
        name = outer.get((g, ports[0]), f"{g}/{net}") if ports else f"{g}/{net}"
        want[name] += [(f"{g}/{i}", p) for i, p in pins if i != "PIN"]

layout = db.Layout()
layout.read(one(f"{RUN}/final/gds/*.gds"))
top = layout.top_cell()
top.flatten(True)
l2n = db.LayoutToNetlist(db.RecursiveShapeIterator(layout, top, []))
stack = [("Metal1", 8), ("Via1", 19), ("Metal2", 10), ("Via2", 29), ("Metal3", 30), ("Via3", 49), ("Metal4", 50)]
layers = [l2n.make_layer(layout.layer(n, 0), name) for name, n in stack]
for i, layer in enumerate(layers):
    l2n.connect(layer)
    if i:
        l2n.connect(layers[i - 1], layer)
l2n.extract_netlist()

have, seen, bad = {}, collections.defaultdict(set), 0
for net, pins in want.items():
    if not pins:
        continue
    found = set()
    for pin in pins:
        for x, y in points[pin]:
            n = l2n.probe_net(layers[0], db.DPoint(x, y))
            found.add(n.cluster_id if n else None)
    if len(found) != 1 or None in found:
        bad += 1
        print("open:", net, len(found), pins[:3])
    for f in found:
        seen[f].add(net)
for nets in seen.values():
    if len(nets) > 1:
        bad += 1
        print("short:", *sorted(nets)[:6])
print(f"{len(want)} nets, {sum(map(len, want.values()))} pins of {len({c for c, _ in points})} cells: {bad} errors")
sys.exit(bad > 0)
