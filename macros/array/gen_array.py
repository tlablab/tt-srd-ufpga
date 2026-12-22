"""Wiring of the CLB array (src/tlablab_ufpga_array.sv): 57 CLB macros in 3 columns of 19.

  gen_array.py config                write config.json and pins.def for LibreLane
  gen_array.py route <in> <out.def>  add all wires to the placed DEF of that run

A general router does not finish this array, although its wiring is regular: the CLBs fill the tile, and leave only a few
kinds of straight tracks. So the wires are drawn here, using what macros/clb/gen_floorplan.py guarantees about every CLB:

  PINS      nets shared by a column run over the CLBs' own Metal4 lines
  LINES     row_n, q and out are Metal3 lines over the whole CLB. row_n goes on into the next column
  LANES     an input from k CLBs back has k Metal4 tracks for itself, and CLB row r uses track r mod k
  passes    other Metal4 tracks that the CLB leaves empty: row selects, outputs, and links between columns
  channels  the Metal3 track along the border of two CLB rows: links between columns. The power vias of the left and
            middle VPWR stripe are left out there, those of the right one keep the rail connected
  margin    eight Metal3 tracks below the array: links from the top of a column to the bottom of the next one

CLB n is in column n // 19 (0 is the right one), row n % 19. Every wire is checked against all others when it is placed.
"""
import json, os, random, re, sys
D = os.path.dirname(os.path.abspath(__file__)); CLB = os.path.join(D, "../clb")
_ns = {"__file__": CLB + "/gen_floorplan.py"}; _s = open(CLB + "/gen_floorplan.py").read()
exec(_s[_s.index("PINS={"):_s.index("tracks=[")], _ns)
PINS, LANES, LINES, VGND, VPWR = (_ns[k] for k in ("PINS", "LANES", "LINES", "VGND", "VPWR"))
SITE, ROW, COLW, Y0, NR, NC, N = .48, 7.56, 65.28, 3.78, 19, 3, 57
WIDTH, HEIGHT = COLW * NC, Y0 + ROW * NR                # placed at (2.88, 0) in the tile
XOFF = 2.88
HW, END, GAP = .1, .145, .21                            # half a wire, wire end beyond a via centre, spacing
R = lambda v: round(v, 3)

def passes():
    """empty Metal4 tracks of the hardened CLB, apart from the lanes; also checks the CLB's side of the contract"""
    lay, m = None, {"Metal3": [], "Metal4": []}
    for l in open(CLB + "/lef/tlablab_ufpga_clb.lef"):
        if q := re.match(r"\s*LAYER (\w+)", l): lay = q.group(1)
        if (q := re.match(r"\s*RECT (\S+) (\S+) (\S+) (\S+)", l)) and lay in m: m[lay].append(tuple(map(float, q.groups())))
    free = {k for k in range(1, 136) if not any(a < k*SITE + HW + GAP - .001 and c > k*SITE - HW - GAP + .001 for a, _, c, _ in m["Metal4"])
            and not any(s - .31 < k*SITE < s + 2.41 for s in (VGND, VPWR))}
    lanes = {round(x / SITE) + i for x, k, _ in LANES.values() for i in range(k)}
    assert lanes <= free, "Metal4 on a lane"
    assert not [r for r in m["Metal3"] if r[1] < .3149 or r[3] > ROW - .3149], "Metal3 in a channel"
    return sorted(free - lanes)

class Wires:
    """Metal4 along x and Metal3 along y, by track, plus vias"""
    def __init__(s): s.v, s.h, s.via, s.jog = {}, {}, [], []
    @staticmethod
    def _free(L, a, b, net): return all(n == net or b + GAP <= c + 1e-6 or d + GAP <= a + 1e-6 for c, d, n in L)
    def vfree(s, x, a, b, net): return s._free(s.v.get(R(x), ()), a, b, net)
    def hfree(s, y, a, b, net): return s._free(s.h.get(R(y), ()), a, b, net)
    def vert(s, x, a, b, net):
        a, b = R(min(a, b)), R(max(a, b)); assert s.vfree(x, a, b, net), ("Metal4", R(x), a, b, net, s.v[R(x)]); s.v.setdefault(R(x), []).append((a, b, net))
    def hori(s, y, a, b, net):
        a, b = R(min(a, b)), R(max(a, b)); assert s.hfree(y, a, b, net), ("Metal3", R(y), a, b, net, s.h[R(y)]); s.h.setdefault(R(y), []).append((a, b, net))
    def cut(s, x, y, net): s.via.append((R(x), R(y), net))

left = lambda col: COLW * (NC - 1 - col)                # left edge of a column
base = lambda row: Y0 + ROW * row
chan = lambda c: Y0 + ROW * c                           # the channel below row c
MARGIN = [R(.42 * i) for i in range(8, 0, -1)]
TOP = HEIGHT                                            # pins end at the edge, .12 above those of the CLBs

def source(n, j, kind):
    m = (n - 1 - j) % N
    return ("o" if kind == "c" and n % 4 > j else "q") + str(m)

def shared(pin):
    if pin[0] in "ud" and pin != "d8": return "ui" + pin[2]                 # but see RIGHT
    return {"d8": "ff_en"}.get(pin, pin)

RIGHT = sorted(p for p, x in PINS.items() if x > VPWR)  # d[0], d[1], d[3]: in column 0, they have pins of their own (ui_r)
DETOUR = {0: 1, 1: 1, 2: 1, 3: 1, 11: 1, 12: 1}         # outputs that go around the bottom into another column, closer to their pins: {g: column}

def edge(k):
    """whether a wire on this track may be a pin: PDNGEN cuts the tile's stripes over the whole array if a pin is this close"""
    return all(k * SITE + HW <= s - .5 or k * SITE - HW >= s + 2.1 + .5 for s in (VGND, VPWR))

def plan(want=None, seed=0):
    """all wires; want: tile x of the row selects and outputs at the top edge, if known"""
    W = Wires(); P = passes(); E = [k for k in P if edge(k)]; pins = {}; rnd = random.Random(seed); want = want or {}
    # --- nets shared by columns
    lines = {}
    for col in range(NC):
        for pin, x in PINS.items():
            net = shared(pin)
            if pin.startswith("word_n"): net = f"word{3*col + int(pin[7])}"
            elif col == 0 and pin in RIGHT: net = f"uir{RIGHT.index(pin)}"
            lines.setdefault(net, []).append((R(left(col) + x), col))
    for net, L in lines.items():
        for x, col in L: W.vert(x, base(0) + .12, TOP, net)
    # every net of all columns takes one channel, up to the last VPWR stripe: beyond that it would cut the rail off
    for c, net in enumerate(["ui%d" % i for i in range(8)] + ["ff_en", "clk", "rst_n"], 1):
        L = [x for x, col in lines[net]]
        W.hori(chan(c), min(L) - END, max(L) + END, net)
        for x in L: W.cut(x, chan(c), net)
    # --- row selects continue from column to column
    for r in range(NR):
        for x in (COLW, 2 * COLW): W.hori(base(r) + LINES["row_n"], x - .3, x + .3, f"row{r}")
    # --- the chain, inside a column
    taps = {}
    bar = lambda net: LINES["out" if net[0] == "o" else "q"]
    for n in range(N):
        col, r = divmod(n, NR)
        for pin, (x0, k, yp) in LANES.items():
            kind, j = pin[0], int(pin[2]); net = source(n, j, kind); x = R(left(col) + x0 + SITE * (r % k)); y = base(r) + yp
            W.cut(x, y, net)
            if pin == "c[0]" and net[0] == "q":         # too close to the q line for a lane of its own: joins r[0], the same net
                x2, y2 = R(left(col) + LANES["r[0]"][0]), base(r) + LANES["r[0]"][2]
                assert source(n, 0, "r") == net and R(x2 - x) == SITE
                W.vert(x, y2 - HW, y + END, net); W.jog.append((x, x2, R(y2), net)); continue
            if r > j:
                yb = base(r - 1 - j) + bar(net); W.vert(x, yb - END, y + END, net); W.cut(x, yb, net)
            else: taps.setdefault((col, net), []).append((x, y))
    # --- from the top of a column to the bottom of the next one, over a pass, a channel, a pass and the margin
    best = None
    poor = lambda col, k: 40 * (col == 1 and k * SITE > 25)     # those tracks lead to the pins of the outputs of this column
    def pick(L): assert L, "no free track"; return rnd.choice(L)
    for t in range(1500):
        w = Wires(); w.v = {k: list(v) for k, v in W.v.items()}; w.h = {k: list(v) for k, v in W.h.items()}; cost = 0
        try:
            jobs = []; out = {}; keep = set()
            for g, col in DETOUR.items():               # output, down to the margin and up in another column
                if t >= 300 and rnd.random() < .3: cost += 150; continue        # there may not be room for all of them
                n = min(4 * g + 3, N - 1); sc, sr = divmod(n, NR); net = f"o{n}"; ys = base(sr) + LINES["out"]; goal = want.get(f"po{g}", XOFF + left(col) + 32) - XOFF - left(col)
                f = pick([k for k in P if (24 < k * SITE < 55 if sc == 0 else k * SITE > 43) and w.vfree(left(sc) + k * SITE, .3, ys + END, net)]); xf = R(left(sc) + f * SITE)
                h = min((k for k in E if (k * SITE > 46 if sc == 0 else k * SITE < 13) and w.vfree(left(col) + k * SITE, .3, TOP, net)), key=lambda k: abs(k * SITE - goal), default=None); assert h, "no track"
                xh = R(left(col) + h * SITE)
                w.vert(xh, MARGIN[0], TOP, net); w.vert(xf, MARGIN[0], ys + END, net); w.cut(xf, ys, net); out[f"po{g}"] = xh; jobs.append((net, [xf, xh], None))
            for (col, net), T in taps.items():
                m = int(net[1:]); sc, sr = divmod(m, NR); ys = base(sr) + bar(net); xs = [x for x, _ in T]
                if col == 0:                            # around: down in the left column, right to the last one
                    f = pick([k for k in P if k * SITE > 43 and w.vfree(left(2) + k * SITE, .3, ys + END, net)]); w.vert(left(2) + f * SITE, MARGIN[0], ys + END, net); feed = (R(left(2) + f * SITE), ys)
                else:
                    ps = [k for k in P if 8 < k * SITE < 46 and w.vfree(left(col) + k * SITE, .3, chan(NR - 1) + END, net)]; mid = sum(xs) / len(xs) - left(col)
                    f = min(rnd.sample(ps, min(5, len(ps))) or [pick(ps)], key=lambda k: abs(k * SITE - mid) + rnd.random() * 6 + poor(col, k) * (rnd.random() < .6)); xf = R(left(col) + f * SITE); cost += poor(col, f)
                    for c in rnd.sample(range(12, NR), 7):
                        for g in rnd.sample([k for k in P if (12.4 < k * SITE < 21 if sc == 0 else 8 < k * SITE < 15)], 5):
                            xg = R(left(sc) + g * SITE); a, b = sorted((ys, chan(c)))
                            if w.hfree(chan(c), xf - END, xg + END, net) and w.vfree(xg, a - END, b + END, net) and w.vfree(xf, .3, chan(c) + END, net): break
                        else: continue
                        break
                    else: raise AssertionError("no channel")
                    w.vert(xf, MARGIN[0], chan(c) + END, net); w.hori(chan(c), xf - END, xg + END, net); w.vert(xg, a - END, b + END, net); w.cut(xg, ys, net); w.cut(xg, chan(c), net); w.cut(xf, chan(c), net)
                    feed = (xf, chan(c)); cost += xg - xf + b - a
                jobs.append((net, xs, (feed, T, col)))
            jobs = [(net, xs, info, xs + ([info[0][0]] if info else [])) for net, xs, info in jobs]; jobs.sort(key=lambda j: min(j[3]))    # by left edge: that needs the fewest tracks
            for net, xs, info, X in jobs:
                a, b = min(X) - END, max(X) + END
                y = next((y for y in (MARGIN if rnd.random() < .5 else MARGIN[::-1]) if w.hfree(y, a, b, net)), None); assert y is not None, "margin full"
                w.hori(y, a, b, net); cost += b - a
                for x in X: w.cut(x, y, net)
                if info:
                    (xf, yf), T, col = info; w.vert(xf, y - END, yf + END, net)
                    if col == 0: w.cut(xf, yf, net)
                    for x, yp in T: w.vert(x, y - END, yp + END, net)
                else:
                    for x in xs: w.vert(x, y - END, MARGIN[0] + END, net)
        except AssertionError as e:
            if e.args and not isinstance(e.args[0], str) and t < 0: raise
            continue
        if best is None or cost < best[0]: best = (cost, w, out)
    assert best, "no way found between the columns"
    w = best[1]; pins.update(best[2]); w.via = W.via + w.via; w.jog = W.jog; W = w
    # --- up to the top edge: outputs from their CLB, row selects from the best column
    ups = [(f"po{g}", f"o{4*g+3}", 4*g+3, "out") for g in range(14)] + [("po14", "o56", 56, "out"), ("po15", "q56", 56, "q")]
    todo = [(p, net, [n // NR], base(n % NR) + LINES[l]) for p, net, n, l in ups] + [(f"row{r}", f"row{r}", [0, 1, 2], base(r) + LINES["row_n"]) for r in range(NR)]
    todo = [t for t in todo if t[0] not in pins]; used = set(pins.values())
    for p, net, cols, y in sorted(todo, key=lambda t: (len(t[2]), t[3])):
        goal = want.get(p, XOFF + left(1) + 32)
        cand = sorted((abs(XOFF + left(c) + k * SITE - goal), c, k) for c in cols for k in E)
        for _, c, k in cand:
            x = R(left(c) + k * SITE)
            if x not in used and W.vfree(x, y - END, TOP, net): break
        else: raise SystemExit(f"no track for {p}")
        W.vert(x, y - END, TOP, net); W.cut(x, y, net); used.add(x); pins[p] = x
    for net, L in lines.items():
        if net.startswith("word"): pins[net] = L[0][0]
        else: pins[net] = min((x for x, *_ in L), key=lambda x: abs(XOFF + x - want.get(net, XOFF + left(1) + 32)))
    assert all(edge((x % COLW) / SITE) for x in pins.values()), "pin next to a power stripe"
    return W, pins

# The PDK's Via3_XY, but no wider than the wires: that one sticks out by 5 nm, which leaves illegal notches between vias on neighbouring tracks
VIA = "tlablab_ufpga_via3"
VIAS = f"- {VIA} + RECT Metal3 ( -145 -100 ) ( 145 100 ) + RECT Via3 ( -95 -95 ) ( 95 95 ) + RECT Metal4 ( -100 -145 ) ( 100 145 ) ;"

def power_vias(W):
    """crossings of power stripes and rails: (net, left edge of the stripe, y, whether a wire takes the place of the vias)"""
    L = [("VGND", R(left(c) + VGND), R(base(r) + ROW / 2), False) for c in range(NC) for r in range(NR)]
    for c in range(NC):
        for k in range(NR + 1):
            x = R(left(c) + VPWR); cut = any(a < x + 2.4 and b > x - .3 for a, b, _ in W.h.get(R(chan(k)), ())); L.append(("VPWR", x, R(chan(k)), cut))
            assert not (cut and (c == 0 or k in (0, NR))), "wire through a power via that has to stay"
    return L

def port(p):
    m = re.match(r"(uir|ui|row|word|po)(\d+)$", p)
    return f"{ {'row': 'row_n', 'word': 'word_n', 'uir': 'ui_r'}.get(m.group(1), m.group(1)) }[{m.group(2)}]" if m else p

def placement():
    return {f"g_clb[{n}].u_clb": (R(left(n // NR)), R(base(n % NR))) for n in range(N)}

def load_want():
    f = D + "/top_edge.json"; return json.load(open(f)) if os.path.exists(f) else {}

def config():
    W, pins = plan(load_want()); u = lambda v: int(round(v * 1000))
    o = ["VERSION 5.8 ;", 'DIVIDERCHAR "/" ;', 'BUSBITCHARS "[]" ;', "DESIGN tlablab_ufpga_array ;", "UNITS DISTANCE MICRONS 1000 ;", f"DIEAREA ( 0 0 ) ( {u(WIDTH)} {u(HEIGHT)} ) ;", f"PINS {len(pins)} ;"]
    for p, x in pins.items():
        q = port(p); o += [f"    - {q} + NET {q} + DIRECTION {'OUTPUT' if p.startswith('po') else 'INPUT'} + USE SIGNAL", "      + PORT", "        + LAYER Metal4 ( -100 -360 ) ( 100 360 )", f"        + PLACED ( {u(x)} {u(TOP - .36)} ) N ;"]
    open(D + "/pins.def", "w").write("\n".join(o + ["END PINS", "END DESIGN"]) + "\n")
    M = "dir::../clb/"; n = "tlablab_ufpga_clb"; C = "dir::../cells/"; S = "pdk_dir::libs.ref/sg13cmos5l_stdcell/lib/sg13cmos5l_stdcell_"
    corners = ("nom_fast_1p32V_m40C", "nom_slow_1p08V_125C", "nom_typ_1p20V_25C")
    cfg = {"//": "LibreLane config to harden the CLB array. Written by gen_array.py: edit that, then run harden.sh",
        "meta": {"version": 2, "flow": "Classic", "substituting_steps": {k: None for k in ("OpenROAD.CutRows", "OpenROAD.GlobalPlacementSkipIO", "OpenROAD.GlobalPlacement", "OpenROAD.DetailedPlacement")}},
        "DESIGN_NAME": "tlablab_ufpga_array", "VERILOG_FILES": ["dir::../../src/tlablab_ufpga_array.sv"],
        "MACROS": {n: {"instances": {i: {"location": list(p), "orientation": "N"} for i, p in placement().items()},
            **{v: [f"{M}{v}/{n}.{e}"] for v, e in (("gds", "gds"), ("lef", "lef"), ("vh", "vh"), ("nl", "nl.v"), ("pnl", "pnl.v"))},
            "lib": {c: [f"{M}lib/{c}/{n}__{c}.lib"] for c in corners}, "spef": {"nom_*": [f"{M}spef/nom/{n}.nom.spef"]}}},
        "EXTRA_VERILOG_MODELS": [C + "verilog/tlablab_ufpga_cells.v"], "EXTRA_SPICE_MODELS": [C + "spice/tlablab_ufpga_cells.spice"],
        "CELL_LIBS": {f"*_{k}": [f"{S}{k}.lib", f"{C}lib/tlablab_ufpga_cells_{k}.lib"] for k in ("typ_1p20V_25C", "slow_1p08V_125C", "fast_1p32V_m40C")},
        "CLOCK_PORT": "clk", "CLOCK_PERIOD": 20,
        "//1": "Four chained CLBs from pin to pin take 15 ns in the slow corner: that leaves 10%, not 20%, of the period for each side of the chip",
        "IO_DELAY_CONSTRAINT": 10, "FP_SIZING": "absolute", "DIE_AREA": [0, 0, WIDTH, HEIGHT], "CORE_AREA": [0, Y0, WIDTH, HEIGHT], "FP_FLIP_SITES": ["CoreSite"],
        "FP_MACRO_HORIZONTAL_HALO": 0, "FP_MACRO_VERTICAL_HALO": 0, "PDN_HORIZONTAL_HALO": 0, "PDN_VERTICAL_HALO": 0,
        "PDN_CFG": "dir::pdn_cfg.tcl", "PDN_VWIDTH": 2.1, "PDN_MULTILAYER": False, "PDN_MACRO_CONNECTIONS": ["g_clb.* VPWR VGND VPWR VGND"], "VDD_PIN": "VPWR", "GND_PIN": "VGND",
        "SYNTH_DIRECT_WIRE_BUFFERING": False, "ERROR_ON_NL_ASSIGN_STATEMENTS": False, "RUN_TAP_ENDCAP_INSERTION": False, "RUN_CTS": False, "RUN_POST_GPL_DESIGN_REPAIR": False, "RUN_POST_CTS_RESIZER_TIMING": False, "RUN_ANTENNA_REPAIR": False,
        "DESIGN_REPAIR_BUFFER_INPUT_PORTS": False, "DESIGN_REPAIR_BUFFER_OUTPUT_PORTS": False, "RUN_FILL_INSERTION": False,
        "FP_DEF_TEMPLATE": "dir::pins.def", "RT_MAX_LAYER": "Metal4", "RUN_KLAYOUT_XOR": False, "MAGIC_DEF_LABELS": False, "ERROR_ON_PDN_VIOLATIONS": False}
    json.dump(cfg, open(D + "/config.json", "w"), indent=2)
    print(len(pins), "pins,", sum(len(v) for v in W.v.values()), "Metal4 and", sum(len(v) for v in W.h.values()), "Metal3 wires,", len(W.via), "vias")

def route(src, dst):
    W, pins = plan(load_want()); t = open(src).read(); u = int(re.search(r"UNITS DISTANCE MICRONS (\d+)", t).group(1)); d = lambda v: int(round(v * u))
    seg = {}
    for x, L in W.v.items():
        for a, b, n in L: seg.setdefault(n, []).append(f"Metal4 ( {d(x)} {d(a + HW)} ) ( {d(x)} {d(b - HW)} )")
    for y, L in W.h.items():
        for a, b, n in L: seg.setdefault(n, []).append(f"Metal3 ( {d(a + HW)} {d(y)} ) ( {d(b - HW)} {d(y)} )")
    for a, b, y, n in W.jog: seg[n].append(f"Metal4 ( {d(a)} {d(y)} ) ( {d(b)} {d(y)} )")
    for x, y, n in dict.fromkeys(W.via): seg[n].append(f"Metal3 ( {d(x)} {d(y)} ) {VIA}")
    # which wires belong to a net of the DEF follows from any CLB pin on it
    i, j = t.index("\nNETS "), t.index("END NETS"); done = set()
    def net(m):
        for n, pin in re.findall(r"\( g_clb\\?\[(\d+)\\?\]\.u_clb (\S+) \)", m.group(0)):
            n = int(n); pin = pin.replace("\\", "")
            if pin in ("q", "out"): name = pin[0] + str(n)
            elif pin == "row_n": name = f"row{n % NR}"
            elif pin.startswith("word_n"): name = f"word{3 * (n // NR) + int(pin[7])}"
            elif pin[0] in "cr" and pin[1] == "[": name = source(n, int(pin[2]), pin[0])
            elif n < NR and pin in RIGHT: name = f"uir{RIGHT.index(pin)}"
            else: name = shared(pin)
            if name in done: raise SystemExit(f"{name} is two nets")
            done.add(name); return m.group(1) + "\n      + ROUTED " + "\n      NEW ".join(seg[name]) + " ;" if name in seg else m.group(0)
        raise SystemExit("net without a CLB: " + m.group(0)[:80])
    nets = re.sub(r"(    - [^;]*?) ;", net, t[i:j]); missing = set(seg) - done
    if missing: raise SystemExit(f"no net for {sorted(missing)}")
    t = t[:i] + nets + t[j:]
    if q := re.search(r"\nVIAS (\d+) ;", t): t = t[:q.start()] + f"\nVIAS {int(q.group(1)) + 1} ;\n    {VIAS}" + t[q.end():]
    else: k = t.index("\nCOMPONENTS "); t = t[:k] + f"\nVIAS 1 ;\n    {VIAS}\nEND VIAS" + t[k:]
    assert u == 1000
    # power vias in the channels, where a wire crosses the stripe
    drop = {(d(x + 1.05), d(y)) for net, x, y, cut in power_vias(W) if cut}
    i, j = t.index("\nSPECIALNETS "), t.index("END SPECIALNETS"); cnt = [0]; out = []
    for l in t[i:j].split("\n"):
        m = re.match(r"(\s*(?:NEW|\+ ROUTED) \w+ \d+ .*?)\( (\d+) (\d+) \) (?:\w*[Vv]ia\w*)", l)
        if m and (int(m.group(2)), int(m.group(3))) in drop: cnt[0] += 1; assert "ROUTED" not in l and ";" not in l; continue
        out.append(l)
    t = t[:i] + "\n".join(out) + t[j:]; open(dst, "w").write(t)
    print(len(done), "nets,", len(drop), "stripe crossings,", cnt[0], "power vias left out")

if __name__ == "__main__":
    if sys.argv[1] == "config": config()
    else: route(*sys.argv[2:])
