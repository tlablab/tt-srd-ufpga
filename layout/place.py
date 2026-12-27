#!/usr/bin/env python3
"""Place all cells of the group macro or of the tile, and write the positions to its config.json (MANUAL_GLOBAL_PLACEMENTS).

    place.py {group|tile} RUN [-s SECONDS] [-n RUNS] [--again]

RUN is the folder of a LibreLane run that got at least as far as OpenROAD.Floorplan (group) or Odb.ApplyDEFTemplate (tile):
it has the netlist, the rows and the pins of the tile. For the group, this also chooses where its pins are, and writes them
to pins.def and the config. Then macros/group/harden.sh has to run before the tile can be placed. Needs g++.

OpenROAD's own placement is fine up to the point where it puts the cells into rows: at more than 80 % full, that makes all
wires about 40 % longer, and the router does not finish.
"""
import argparse, glob, json, os, re, subprocess, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
SITE, ROW = 0.48, 3.78
BIN_ROWS, BIN_SITES = 3, 24
CONFIG = {"group": "../macros/group/config.json", "tile": "../src/config.json"}
FULL = {"group": 0.95, "tile": 0.70}  # most that a bin should be filled

# Pins of the group. The tile stacks five groups, every other one upside down, and connects them with straight Metal4
# wires on tracks that the group keeps free for them (LANES). What all groups share is a Metal4 line over the whole height.
# The others are Metal3 bars across several lanes, so that the wire of each group can take another one:
GROUPS = 5
LANES = {
    "group_n": (["group_n"], GROUPS),
    **{f"out{i}": ([f"out[{i}]"], GROUPS if i % 2 else 3) for i in range(4)},  # out[0] and [2] of 3 groups have a pin
    **{f"q{i}": ([f"q[{i}]", f"q_below[{i}]"], 3) for i in range(4)},  # up or down to the next group, and once all the way
}
STRIPES = [round(x + 50 * i, 2) for i in range(4) for x in (10.0, 14.1)]  # centres of the power stripes, VPWR first
STRIPE = 2.1
CLEAR = 0.46  # PDNGEN cuts a stripe if Metal4 of the group is closer than this


def read_lef(path):
    """Size and pin centres of every cell."""
    cells, cell, pin = {}, None, None
    for line in open(path):
        w = line.split()
        if not w:
            continue
        if w[0] == "MACRO":
            cell = cells[w[1]] = {"pins": {}}
        elif cell and w[0] == "SIZE":
            cell["w"], cell["h"] = float(w[1]), float(w[3])
        elif cell and w[0] == "PIN":
            pin = cell["pins"].setdefault(w[1], [])
        elif w[0] == "END" and len(w) > 1 and cell and w[1] in cell["pins"]:
            pin = None
        elif w[0] == "RECT" and pin is not None:
            pin.append([float(x) for x in w[1:5]])
    for c in cells.values():
        for name, r in c["pins"].items():
            if r:
                x0, y0, x1, y1 = (f(v) for f, v in zip((min, min, max, max), zip(*r)))
                c["pins"][name] = ((x0 + x1) / 2, (y0 + y1) / 2)
    return cells


def read_def(path):
    text = open(path).read()
    part = lambda name: re.search(rf"^{name} \d+ ;\n(.*?)^END {name}", text, re.S | re.M)[1]
    cells = dict(re.findall(r"^\s*- (\S+) (\S+)", part("COMPONENTS"), re.M))
    pins = {}
    for item in re.split(r"^\s*- ", part("PINS"), flags=re.M)[1:]:
        if m := re.search(r"PLACED \( (-?\d+) (-?\d+) \)", item):
            pins[item.split()[0]] = (int(m[1]) / 1000, int(m[2]) / 1000)
    nets = {}
    for item in re.split(r"^\s*- ", part("NETS"), flags=re.M)[1:]:
        nets[item.split()[0]] = re.findall(r"\( (\S+) (\S+) \)", item.split("+")[0])
    placed = {}
    for item in re.split(r"^\s*- ", part("COMPONENTS"), flags=re.M)[1:]:
        if m := re.search(r"FIXED \( (-?\d+) (-?\d+) \) (\w+)", item):
            placed[item.split()[0]] = (int(m[1]) / 1000, int(m[2]) / 1000, m[3])
    rows = [(int(x) / 1000, int(y) / 1000, o, int(n)) for x, y, o, n in re.findall(r"^ROW \S+ \S+ (\d+) (\d+) (\S+) DO (\d+)", text, re.M)]
    return cells, placed, pins, nets, sorted(rows, key=lambda r: r[1])


def write_pins(path, width, height, nets, pads, tracks, centre):
    """Write pins.def, and return the Metal4 lanes that the group's own wires may not use."""
    out, lanes = [], []

    def pin(name, layer, x, y, w, h):
        way = "OUTPUT" if re.match(r"(out|q)\[", name) else "INPUT"
        dx, dy = round(w * 500), round(h * 500)
        out.append(f"""    - {name} + NET {name} + DIRECTION {way} + USE SIGNAL
      + PORT
        + LAYER {layer} ( {-dx} {-dy} ) ( {dx} {dy} )
        + PLACED ( {round(x * 1000)} {round(y * 1000)} ) N ;""")

    for (name, (pins, n)), t in zip(pads.items(), tracks):
        if name not in LANES:
            pin(name, "Metal4", t * SITE, height / 2, 0.2, height - 0.24)
            continue
        lanes += [(t + i) * SITE for i in range(n)]
        used = []
        for p in pins:
            # On a Metal3 track near the middle of the net, clear of the rails with their power vias
            free = [k for k in range(3, round(height / 0.42) - 2) if min(k % 9, 9 - k % 9) > 1 and all(abs(k - u) > 2 for u in used)]
            k = min(free, key=lambda k: abs(k * 0.42 - centre[p]))
            used.append(k)
            pin(p, "Metal3", (t + (n - 1) / 2) * SITE, k * 0.42, (n - 1) * SITE + 0.4, 0.2)
    head = f"""VERSION 5.8 ;
DIVIDERCHAR "/" ;
BUSBITCHARS "[]" ;
DESIGN tlablab_ufpga_group ;
UNITS DISTANCE MICRONS 1000 ;
DIEAREA ( 0 0 ) ( {round(width * 1000)} {round(height * 1000)} ) ;
PINS {len(out)} ;"""
    open(path, "w").write("\n".join([head, *out, "END PINS", "END DESIGN"]) + "\n")
    return lanes


def edge_rails(stripe, rows):
    """Rails at the lower or upper edge of the group that a stripe has vias to: the VGND rails are the even ones."""
    return [k for k in (0, rows) if k % 2 == 1 - stripe % 2]


def obstructions(lanes, width, height):
    """ROUTING_OBSTRUCTIONS: the lanes, and room for the tile's power stripes and their vias, see gen_lef.py."""
    r = lambda *v: [round(x, 3) for x in v]
    obs = [["Metal4", *r(x - 0.1, 0, x + 0.1, height)] for x in lanes]
    for i, x in enumerate(STRIPES):
        a, b = x - STRIPE / 2 - 0.24, x + STRIPE / 2 + 0.24
        obs.append(["Metal4", *r(x - STRIPE / 2 - CLEAR, 0, x + STRIPE / 2 + CLEAR, height)])
        for k in edge_rails(i, round(height / ROW)):
            obs += [[m, *r(a, max(0, k * ROW - 0.48), b, min(height, k * ROW + 0.48))] for m in ("Metal2", "Metal3")]
    return obs


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("what", choices=CONFIG)
    ap.add_argument("run")
    ap.add_argument("-s", type=float, default=60, metavar="SECONDS")
    ap.add_argument("-n", type=int, default=max(1, (os.cpu_count() or 2) - 2), metavar="RUNS", help="runs with different seeds")
    ap.add_argument("--again", action="store_true", help="improve the placement in config.json instead of starting from scratch")
    a = ap.parse_args()
    group = a.what == "group"
    path = os.path.join(HERE, CONFIG[a.what])

    resolved = json.load(open(os.path.join(a.run, "resolved.json")))
    lefs = resolved["CELL_LEFS"]
    size = {}
    for f in [lefs] if isinstance(lefs, str) else lefs:
        size |= read_lef(f)
    step = "openroad-floorplan" if group else "odb-applydeftemplate"
    cells, placed, pins, nets, rows = read_def(sorted(glob.glob(os.path.join(a.run, f"*-{step}/*.def")))[-1])
    macros = {n: read_lef(os.path.join(HERE, "../macros/group/lef/tlablab_ufpga_group.lef"))[t] for n, t in cells.items() if t not in size}
    cells = {n: t for n, t in cells.items() if t in size}
    top = max((placed[n][1] + m["h"] for n, m in macros.items()), default=0)
    rows = [r for r in rows if r[1] > top - 0.01]
    x0, y0, first, sites = rows[0]
    height = len(rows) * ROW
    assert all(r[2] == ("N", "FS")[(i + (first == "FS")) % 2] and abs(r[1] - y0 - i * ROW) < 1e-6 for i, r in enumerate(rows))
    names = [n.replace("\\", "") for n in cells]
    index = {n: i for i, n in enumerate(cells)}
    widths = [round(size[t]["w"] / SITE) for t in cells.values()]

    config = open(path).read()
    block = re.search(r'"MANUAL_GLOBAL_PLACEMENTS": (\{.*?\n  \})', config, re.S)
    old = json.loads(block[1]) if a.again else {}
    start = []
    for n in names:
        if p := old.get(n):
            x, y = p["location"]
            start.append(f"{round((y - y0) / ROW)} {round((x - x0) / SITE)} {int(p['orientation'] in ('FN', 'S'))}")
        else:
            assert not a.again, f"{n} is not in config.json"
            start.append("-1 -1 0")

    pads, taken = {}, []
    if group:
        shared = [n for n, p in nets.items() if any(i == "PIN" for i, _ in p)]
        shared = sorted({n.replace("\\", "") for n in shared} - {p for ps, _ in LANES.values() for p in ps})
        pads = {n: ([n], 1) for n in shared} | LANES
        taken = [t for t in range(sites) if t < 1 or t > sites - 2 or any(abs(t * SITE - x) < STRIPE / 2 + CLEAR + 0.1 for x in STRIPES)]
    pad_of = {p: len(names) + i for i, (ps, _) in enumerate(pads.values()) for p in ps}
    pad_start = [-1] * len(pads)
    if a.again and group:
        text = open(os.path.join(os.path.dirname(path), "pins.def")).read()
        at = {n: int(x) / 1000 / SITE for n, x in re.findall(r"- (\S+) \+ NET.*?PLACED \( (\d+)", text, re.S)}
        pad_start = [round(at[ps[0]] - (n - 1) / 2) for ps, n in pads.values()]

    body = [f"{len(rows)} {sites} {SITE} {ROW} {FULL[a.what]} {BIN_ROWS} {BIN_SITES} {int(first == 'FS')}", str(len(names))]
    body += [f"{w} {s}" for w, s in zip(widths, start)]
    body += [str(len(pads)), *(f"{n} {t}" for (_, n), t in zip(pads.values(), pad_start)), str(len(taken)), " ".join(map(str, taken))]
    lines = []
    for net, ps in nets.items():
        out = []
        for inst, pin in ps:
            pin = pin.replace("\\", "")
            if inst == "PIN" and group:
                out.append((pad_of[pin], 0, 0))
            elif inst == "PIN":
                out.append((-1, pins[pin][0] - x0, pins[pin][1] - y0))
            elif inst in macros:  # the wire comes up on one of the pin's lanes
                out.append((-1, placed[inst][0] + macros[inst]["pins"][pin][0] - x0, 0))
            else:
                out.append((index[inst], *size[cells[inst]]["pins"][pin]))
        if len(out) > 1 and any(i >= 0 for i, _, _ in out):
            lines.append(f"1 {len(out)} " + " ".join(f"{i} {x:.3f} {y:.3f}" for i, x, y in out))
    body += [str(len(lines)), *lines]
    print(f"{len(names)} cells on {sum(widths)} of {len(rows) * sites} sites, {len(lines)} nets, {len(pads)} pads")

    with tempfile.TemporaryDirectory() as tmp:
        exe = os.path.join(tmp, "anneal")
        subprocess.run(["g++", "-O3", "-march=native", "-o", exe, os.path.join(HERE, "anneal.cpp")], check=True)
        problem = os.path.join(tmp, "problem")
        runs = []
        for seed in range(a.n):
            open(f"{problem}{seed}", "w").write(f"{a.s} {seed} {0.6 if a.again else 60} " + "\n".join(body) + "\n")
            runs.append(subprocess.Popen([exe], stdin=open(f"{problem}{seed}"), stdout=subprocess.PIPE, text=True))
        results = [r.communicate()[0].split("\n") for r in runs]
        assert all(r.returncode == 0 for r in runs), "annealing failed"
    results.sort(key=lambda r: float(r[0].split()[0]))
    print("cost, wire length in um:", ", ".join(r[0] for r in results[:3]), "... worst", results[-1][0])

    place, up = {}, int(first == "FS")
    for n, line in zip(names, results[0][1:]):
        r, s, m = map(int, line.split())
        place[n] = ([round(x0 + s * SITE, 2), round(y0 + r * ROW, 2)], ("S" if m else "FS") if (r + up) % 2 else ("FN" if m else "N"))
    entries = [f'    {json.dumps(n)}: {{"location": {json.dumps(p)}, "orientation": "{o}"}}' for n, (p, o) in place.items()]
    new = "{\n" + ",\n".join(entries) + "\n  }"
    config = config[: block.start(1)] + new + config[block.end(1) :]
    if group:
        tracks = [int(t) for t in results[0][1 + len(names) : 1 + len(names) + len(pads)]]
        centre = {}
        for net, ps in nets.items():
            ys = [place[i.replace("\\", "")][0][1] + ROW / 2 for i, _ in ps if i != "PIN"]
            for i, p in ps:
                if i == "PIN":
                    centre[p.replace("\\", "")] = sum(ys) / len(ys)
        lanes = write_pins(os.path.join(os.path.dirname(path), "pins.def"), sites * SITE, height, nets, pads, tracks, centre)
        obs = ",\n".join("    " + json.dumps(o) for o in obstructions(lanes, sites * SITE, height))
        config = re.sub(r'"ROUTING_OBSTRUCTIONS": \[.*?\n  \]', lambda _: f'"ROUTING_OBSTRUCTIONS": [\n{obs}\n  ]', config, flags=re.S)
    open(path, "w").write(config)


if __name__ == "__main__":
    main()
