"""Place the tile's row of standard cells above the CLB array, and choose where the array's wires leave it at the top edge.

  place_glue.py [seconds] [seeds]

Simulated annealing of the horizontal wiring, twice: first with row selects and outputs free to leave the array anywhere,
which gives top_edge.json, the wishes for gen_array.py; then with the pins that it could give them. The cells' positions go
to src/config.json. Afterwards the array has to be hardened again, as its pins moved.
Needs the netlist of a LibreLane run (synthesis) to know the connections: the newest
of runs/<any>/*yosys-synthesis/*.nl.v and src/runs/..., and the tile's template in tt/. Needs g++."""
import glob, json, os, re, subprocess, sys, tempfile
import gen_array as A
D = os.path.dirname(os.path.abspath(__file__)); SITE, X0, NSITE, YROW, LIMIT, WEIGHT = .48, 2.88, 409, 147.42, 10, 3
PDK = os.path.expanduser(os.environ.get("PDK_ROOT", "~/.ciel")) + "/ciel/ihp-sg13/versions/e73adb4045731ddec21634146d536380057f6a26/ihp-sg13cmos5l"
def lef():
    """{cell: (sites, {pin: centre x in um})}"""
    r = {}
    for n, b in re.findall(r"^MACRO (\S+)(.*?)^END \1", open(PDK + "/libs.ref/sg13cmos5l_stdcell/lef/sg13cmos5l_stdcell.lef").read(), re.M | re.S):
        w = float(re.search(r"SIZE\s+(\S+) BY", b).group(1)); p = {}
        for q, c in re.findall(r"^  PIN (\S+)(.*?)^  END \1", b, re.M | re.S):
            xs = [float(v) for m in re.findall(r"RECT\s+(\S+)\s+\S+\s+(\S+)", c) for v in m]; p[q] = (min(xs) + max(xs)) / 2
        r[n] = (round(w / SITE), p, w)
    return r
def netlist():
    """{instance: (cell, {pin: net})}"""
    f = max((f for r in ("runs", "src/runs") for f in glob.glob(f"{D}/../../{r}/*/*yosys-synthesis/*.nl.v")), key=os.path.getmtime); cells = {}
    for c, n, b in re.findall(r"^\s*(\S+) (\\\S+ |\S+) \((.*?)\);", open(f).read(), re.M | re.S):
        cells[n.strip().lstrip("\\")] = (c, {p: v.strip().lstrip("\\").strip() for p, v in re.findall(r"\.(\w+)\s*\(([^{}()]*(?:\{[^}]*\})?)\)", b)})
    return cells
def tile_pins():
    return {p: int(x) / 1000 for p, x in re.findall(r"- (\S+) \+ NET.*?PLACED \( (\d+) \d+ \)", open(D + "/../../tt/tech/ihp-sg13cmos5l/def/tt_block_1x1_pgvdd.def").read(), re.S)}
def output(g): return f"uo_out[{g}]" if g < 8 else f"uio_out[{g - 8}]"
def problem(pins=None):
    """nets as (cell pins, fixed x, alternatives of which the closest counts). pins: the array's, or None while they are free"""
    L = lef(); cells = {n: c for n, c in netlist().items() if c[0] in L}; tp = tile_pins(); nets = {}
    for n, (c, ps) in cells.items():
        for p, v in ps.items(): nets.setdefault(v, []).append((n, p))
    # nets of the array, by the cell that drives them (synthesis may name them after any alias)
    drv = {**{f"ui{k}": (f"g_buf[{k}].u_ui", "X") for k in range(8)}, "clk": ("u_clk", "X"), "rst_n": ("u_rst", "X"), "ff_en": ("u_ff_en", "X"), "po15": ("u_q", "A"),
           **{f"row{r}": (f"g_row[{r}].{'g_hi' if r < 16 else 'g_top'}.u_row", "Y") for r in range(19)}, **{f"word{3*c+w}": (f"g_col[{c}].u_word{w}", "Y") for c in range(3) for w in range(3)}}
    own = {cells[i][1][p]: n for n, (i, p) in drv.items()}; twin = {f"ui{p[2]}": f"uir{i}" for i, p in enumerate(A.RIGHT)}
    lines = {}
    for c in range(3):
        for pin, x in A.PINS.items(): lines.setdefault(f"word{3*c + int(pin[7])}" if pin.startswith("word_n") else A.shared(pin), []).append(X0 + A.left(c) + x)
    names = list(cells); ix = {n: i for i, n in enumerate(names)}; N = []
    for v, ps in nets.items():
        fixed, near = [tp[v]] if v in tp else [], []
        if n := own.get(v):
            if pins: fixed.append(X0 + pins[n])
            if n in twin: fixed.append(X0 + A.PINS[A.RIGHT[int(twin[n][3])]] + A.left(0))
            if pins: pass
            elif n in lines: near = lines[n]
            elif n == "po15": near = [X0 + A.left(2) + 32]
        if len(ps) + len(fixed) + len(near) < 2 and not (n and n.startswith("row")): raise SystemExit(f"net {v} has one pin")
        N.append(([(ix[n], L[cells[n][0]][1][p]) for n, p in ps], fixed, near))
    for g in range(15):                         # straight from the array to the tile's pins: at first, from the closest point of the CLB's column
        c = A.DETOUR.get(g, min(4 * g + 3, 56) // 19); a, b = X0 + A.left(c) + 3.4, X0 + A.left(c) + 63.8; x = tp[output(g)]
        N.append(([], [x, X0 + pins[f"po{g}"] if pins else min(max(x, a), b)], []))
    return names, [L[cells[n][0]][0] for n in names], [L[cells[n][0]][2] for n in names], N, drv
def best_of(P, sec, seeds, start=None):
    """run anneal.cpp with several seeds, from a placement or from scratch: ([x], [flipped])"""
    names, W, WU, N, _ = P; exe = os.path.join(tempfile.mkdtemp(), "anneal"); subprocess.run(["g++", "-O3", "-march=native", f"-DWEIGHT={WEIGHT}", "-o", exe, D + "/anneal.cpp"], check=True)
    row = lambda L: " ".join([str(len(L)), *(str(v) for v in L)])
    body = "\n".join([f"{NSITE} {len(W)} {len(N)}"] + [f"{w} {u} {start[0][i] if start else -1} {int(start[1][i]) if start else 0}" for i, (w, u) in enumerate(zip(W, WU))]
                     + [" ".join([str(len(p)), *(f"{i} {o}" for i, o in p)]) + " " + row(f) + " " + row(n) for p, f, n in N])
    run = [subprocess.Popen([exe], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True) for _ in range(seeds)]
    for k, r in enumerate(run): r.stdin.write(f"{sec} {k} {LIMIT} {5 if start else 200}\n{body}\n"); r.stdin.close()
    out = min((r.stdout.read().split("\n") for r in run), key=lambda o: float(o[0].split()[0])); _, wire, most = out[0].split()
    print(f"{len(names)} cells, {sum(W)} of {NSITE} sites, {len(N)} nets, {float(wire):.0f} um, at most {most} nets across any point")
    return [float(l.split()[0]) for l in out[1:len(W) + 1]], [l.split()[1] == "1" for l in out[1:len(W) + 1]]
if __name__ == "__main__":
    sec = float(sys.argv[1]) if len(sys.argv) > 1 else 25; seeds = int(sys.argv[2]) if len(sys.argv) > 2 else 16
    P = problem(); X, f = best_of(P, sec, seeds); names, _, WU, _, drv = P; L = lef(); cells = netlist(); tp = tile_pins(); want = {f"po{g}": tp[output(g)] for g in range(15)}
    for n, (i, p) in drv.items(): k = names.index(i); o = L[cells[i][0]][1][p]; want[n] = round(X[k] + (WU[k] - o if f[k] else o), 2)
    json.dump(want, open(D + "/top_edge.json", "w"), indent=1); pins = A.plan(want)[1]
    print("array pins off their wish by at most %.1f um" % max(abs(X0 + pins[n] - x) for n, x in want.items() if not n.startswith("word")))
    P = problem(pins); X, f = best_of(P, sec, seeds, (X, f)); names = P[0]
    rows = ",\n".join(f'    "{names[i]}": {{"location": [{X[i]:.2f}, {YROW}], "orientation": "{"S" if f[i] else "FS"}"}}' for i in sorted(range(len(names)), key=lambda i: X[i]))
    F = D + "/../../src/config.json"; s = open(F).read()
    s, k = re.subn(r'  "MANUAL_GLOBAL_PLACEMENTS": \{.*?\},\n(?=  "MACROS)', lambda m: '  "MANUAL_GLOBAL_PLACEMENTS": {\n' + rows + "\n  },\n", s, flags=re.S); assert k == 1; open(F, "w").write(s)
