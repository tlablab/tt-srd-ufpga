#!/usr/bin/env python3
"""Place all cells of the tile and write the positions to src/config.json (MANUAL_GLOBAL_PLACEMENTS).

    place.py RUN [-s SECONDS] [-n RUNS] [--again]

RUN is the folder of a LibreLane run of the tile that got at least as far as Odb.ApplyDEFTemplate: it has the netlist and
the pins. Needs g++. OpenROAD's own placement is fine up to the point where it puts the cells into rows: at more than 80 %
full, as this tile is, that makes all wires about 40 % longer, and the router does not finish.
"""
import argparse, glob, json, os, re, subprocess, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
CONFIG = os.path.join(HERE, "../src/config.json")
SITE, ROW = 0.48, 3.78
FULL, BIN_ROWS, BIN_SITES = 0.90, 3, 24  # most that a bin of the tile should be filled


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
            cell["w"] = float(w[1])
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
    rows = [(int(x) / 1000, int(y) / 1000, o, int(n)) for x, y, o, n in re.findall(r"^ROW \S+ \S+ (\d+) (\d+) (\S+) DO (\d+)", text, re.M)]
    return cells, pins, nets, sorted(rows, key=lambda r: r[1])


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("run")
    ap.add_argument("-s", type=float, default=60, metavar="SECONDS")
    ap.add_argument("-n", type=int, default=max(1, (os.cpu_count() or 2) - 2), metavar="RUNS", help="runs with different seeds")
    ap.add_argument("--again", action="store_true", help="improve the placement in config.json instead of starting from scratch")
    a = ap.parse_args()

    resolved = json.load(open(os.path.join(a.run, "resolved.json")))
    lefs = resolved["CELL_LEFS"]
    size = {}
    for f in [lefs] if isinstance(lefs, str) else lefs:
        size |= read_lef(f)
    cells, pins, nets, rows = read_def(sorted(glob.glob(os.path.join(a.run, "*-odb-applydeftemplate/*.def")))[-1])
    x0, y0, _, sites = rows[0]
    assert [r[2] for r in rows[:2]] == ["N", "FS"] and all(abs(r[1] - y0 - i * ROW) < 1e-6 for i, r in enumerate(rows))
    names = [n.replace("\\", "") for n in cells]
    index = {n: i for i, n in enumerate(cells)}
    widths = [round(size[t]["w"] / SITE) for t in cells.values()]

    config = open(CONFIG).read()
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

    body = [f"{len(rows)} {sites} {SITE} {ROW} {FULL} {BIN_ROWS} {BIN_SITES}", str(len(names))]
    body += [f"{w} {s}" for w, s in zip(widths, start)]
    lines = []
    for net, ps in nets.items():
        out = []
        for inst, pin in ps:
            if inst == "PIN":
                out.append((-1, pins[pin][0] - x0, pins[pin][1] - y0))
            else:
                out.append((index[inst], *size[cells[inst]]["pins"][pin]))
        if len(out) > 1:
            lines.append(f"1 {len(out)} " + " ".join(f"{i} {x:.3f} {y:.3f}" for i, x, y in out))
    body += [str(len(lines)), *lines]
    print(f"{len(names)} cells on {sum(widths)} of {len(rows) * sites} sites, {len(lines)} nets")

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

    place = {}
    for n, line in zip(names, results[0][1:]):
        r, s, m = map(int, line.split())
        place[n] = ([round(x0 + s * SITE, 2), round(y0 + r * ROW, 2)], ("S" if m else "FS") if r % 2 else ("FN" if m else "N"))
    entries = [f'    {json.dumps(n)}: {{"location": {json.dumps(p)}, "orientation": "{o}"}}' for n, (p, o) in place.items()]
    new = "{\n" + ",\n".join(entries) + "\n  }"
    open(CONFIG, "w").write(config[: block.start(1)] + new + config[block.end(1) :])


if __name__ == "__main__":
    main()
