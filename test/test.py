# SPDX-FileCopyrightText: © 2026 Samuel Darrall
# SPDX-License-Identifier: Apache-2.0

import random
from dataclasses import dataclass, replace

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, Timer

# Must match src/project.sv and src/tlablab_ufpga_group.sv
N_GROUP = 5
N_CLB = 4 * N_GROUP
N_UI = 8
N_OUT = 16
K = 4
LUT_BITS = 1 << K
N_WORD = 15  # config words per group
CLEAR = 0x80  # clears the configuration
NO_ADDR = 0xFF  # selects no config word

# LUT input sources (isel values)
SRC_Q = 0  # q of CLB (n-j) % 20
SRC_OUT = 1  # out of CLB n-1-j if in the same group of four, else q of CLB (n-1-j) % 20
SRC_LINE1 = 2  # line (j+1) % 4
SRC_LINE = 3  # line j of the group

# CLBs whose out can go on a line of any group
EXPORTS = [4 * g + 3 for g in range(N_GROUP)] + [4 * g + 1 for g in range(N_GROUP)]
# The CLBs behind uo_out[0..7], uio_out[0..7]
PINS = EXPORTS + [0, 2, 4, 6, 8, 10]


# ------------------------------------------------------------------------------
# Configuration helpers
# ------------------------------------------------------------------------------
def lut_init(func):
    """Truth table for func(in0, in1, in2, in3) -> bool."""
    init = 0
    for idx in range(LUT_BITS):
        bits = [(idx >> b) & 1 for b in range(K)]
        if func(*bits):
            init |= 1 << idx
    return init


def ui(i):
    """Line source: ui_in[i]."""
    return i


def ex(n):
    """Line source: out of CLB n, which must be an export."""
    return N_UI + EXPORTS.index(n)


@dataclass(frozen=True)
class Clb:
    lut: int = 0
    ff_en: bool = False
    isel: tuple = (SRC_LINE,) * K


def clb(func, ff_en=False, isel=(SRC_LINE,) * K):
    return Clb(lut_init(func), ff_en, tuple(isel))


ZERO = Clb()


class Config:
    """A whole configuration: 20 CLBs, and the source of 4 lines for each of the 5 groups."""

    def __init__(self, clbs=(), lines=(), lines_all=(0, 0, 0, 0)):
        self.clbs = list(clbs) + [ZERO] * (N_CLB - len(clbs))
        self.lines = [list(x) for x in lines] + [list(lines_all) for _ in range(N_GROUP - len(lines))]
        assert len(self.clbs) == N_CLB and len(self.lines) == N_GROUP

    @staticmethod
    def rand(rng):
        """Random bits, with registers switched on until no combinational loop is left."""
        clbs = [
            Clb(rng.getrandbits(LUT_BITS), bool(rng.getrandbits(1)), tuple(rng.randrange(4) for _ in range(K)))
            for _ in range(N_CLB)
        ]
        cfg = Config(clbs, [[rng.randrange(32) for _ in range(4)] for _ in range(N_GROUP)])
        while loop := cfg.loop():
            n = rng.choice(loop)
            cfg.clbs[n] = replace(cfg.clbs[n], ff_en=True)
        return cfg

    def source(self, n, j):
        """What LUT input j of CLB n sees: ("ui", i), ("out", clb) or ("q", clb)."""
        s, m = self.clbs[n].isel[j], n - 1 - j
        if s == SRC_Q:
            return "q", (n - j) % N_CLB
        if s == SRC_OUT:
            return ("out", m) if m >= n // 4 * 4 else ("q", m % N_CLB)
        code = self.lines[n // 4][(j + (s == SRC_LINE1)) % 4]
        if code < N_UI:
            return "ui", code
        return "out", EXPORTS[code - N_UI if code < 16 else 8 + (code & 1)]

    def comb(self, n):
        """CLBs whose LUT output reaches CLB n's LUT within the same clock."""
        sources = (self.source(n, j) for j in range(K))
        return {m for kind, m in sources if kind == "out" and not self.clbs[m].ff_en}

    def order(self):
        """CLBs in the order that signals pass them, without those in or behind a loop."""
        order, left = [], set(range(N_CLB))
        while ready := [n for n in sorted(left) if not self.comb(n) & left]:
            order += ready
            left -= set(ready)
        return order

    def loop(self):
        return sorted(set(range(N_CLB)) - set(self.order()))

    def group_words(self, g):
        """The 15 config words of a group."""
        words = []
        for c in self.clbs[4 * g : 4 * g + 4]:
            words += [c.lut & 0xFF, c.lut >> 8, sum(s << (2 * j) for j, s in enumerate(c.isel))]
        rest = sum((self.lines[g][i] | self.clbs[4 * g + i].ff_en << 5) << (6 * i) for i in range(4))
        return words + [(rest >> (8 * i)) & 0xFF for i in range(3)]

    def writes(self):
        """(address, data) of every write: registers and lines, then input selects, then LUTs. In this order every path
        that exists on the way is also in the finished configuration, so that no loop closes in between."""
        words = [(g << 4 | w, x) for g in range(N_GROUP) for w, x in enumerate(self.group_words(g))]
        rank = lambda w: 0 if w >= 12 else 1 if w % 3 == 2 else 2
        return [(CLEAR, 0)] + sorted(words, key=lambda x: rank(x[0] & 15))


class Fabric:
    """Reference model of the configured fabric."""

    def __init__(self, cfg):
        assert not cfg.loop()
        self.cfg = cfg
        self.order = cfg.order()
        self.q = [0] * N_CLB

    def _eval(self, ui):
        out, lut_out = [0] * N_CLB, [0] * N_CLB
        for n, c in enumerate(self.cfg.clbs):
            if c.ff_en:
                out[n] = self.q[n]
        for n in self.order:
            idx = 0
            for j in range(K):
                kind, i = self.cfg.source(n, j)
                idx |= {"ui": ui >> i & 1, "q": self.q[i % N_CLB], "out": out[i % N_CLB]}[kind] << j
            lut_out[n] = (self.cfg.clbs[n].lut >> idx) & 1
            if not self.cfg.clbs[n].ff_en:
                out[n] = lut_out[n]
        return out, lut_out

    def outputs(self, ui):
        out, _ = self._eval(ui)
        return sum(out[n] << i for i, n in enumerate(PINS))

    def clock(self, ui):
        _, self.q = self._eval(ui)


# ------------------------------------------------------------------------------
# Pin helpers. Pins only change in the middle of the low half of clk
# ------------------------------------------------------------------------------
async def low(dut):
    await FallingEdge(dut.clk)
    await Timer(2, units="us")


def outputs(dut):
    return (int(dut.uio_out.value) << 8) | int(dut.uo_out.value)


async def enter_config(dut):
    await low(dut)
    dut.uio_in.value = NO_ADDR
    dut.rst_n.value = 0


async def write(dut, addr, data):
    """One config write; the word is written while clk is high."""
    await low(dut)
    dut.uio_in.value = addr
    dut.ui_in.value = data


async def leave_config(dut, ui=0):
    await low(dut)
    dut.uio_in.value = NO_ADDR
    dut.ui_in.value = ui
    dut.rst_n.value = 1


async def load(dut, cfg):
    """Clear, write a whole configuration, then run."""
    await enter_config(dut)
    for addr, data in cfg.writes():
        await write(dut, addr, data)
    await leave_config(dut)


async def setup(dut):
    clock = Clock(dut.clk, 10, units="us")
    cocotb.start_soon(clock.start(start_high=False))

    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = NO_ADDR
    dut.rst_n.value = 0


async def check_cycles(dut, model, cycles, seed):
    """Drive random ui_in for some clocks, checking all outputs against the model."""
    rng = random.Random(seed)
    for cycle in range(cycles):
        ui = rng.getrandbits(8)
        dut.ui_in.value = ui
        await Timer(1, units="us")
        assert outputs(dut) == model.outputs(ui), f"cycle {cycle}, ui_in={ui:08b}"
        await low(dut)
        model.clock(ui)


async def settle(dut):
    await Timer(1, units="us")
    return outputs(dut)


# ------------------------------------------------------------------------------
# Tests
# ------------------------------------------------------------------------------
@cocotb.test()
async def test_io_enables(dut):
    """uio is the config address while rst_n is low, and an output otherwise."""
    await setup(dut)
    await enter_config(dut)
    await Timer(1, units="us")
    assert int(dut.uio_oe.value) == 0x00
    await leave_config(dut)
    await Timer(1, units="us")
    assert int(dut.uio_oe.value) == 0xFF


@cocotb.test()
async def test_input_select(dut):
    """Every CLB passes one LUT input through; check every source of every input."""
    await setup(dut)

    for j in range(K):
        for src in range(4):
            # CLBs with an even number take the source under test from CLBs that show pins, and the other way round
            for odd in range(2):
                clbs = [
                    clb(lambda *x, j=j: x[j], isel=(src if n % 2 == odd else SRC_LINE,) * K) for n in range(N_CLB)
                ]
                cfg = Config(clbs, [[(g + i) % 8 for i in range(4)] for g in range(N_GROUP)])
                await load(dut, cfg)
                await check_cycles(dut, Fabric(cfg), 24, seed=16 * j + src)


@cocotb.test()
async def test_lines(dut):
    """Every line of every group carries every input pin and every export."""
    await setup(dut)

    # CLBs 0-2 of the groups are a shift register, so that all of them hold something else. CLB 3 takes the line under
    # test, and mixes in a register of its own group to differ from the other CLBs 3
    for l in range(4):
        spare = 2 if l == 1 else 1
        shift0 = clb(lambda a, b, c, d: c, True, (SRC_LINE, SRC_LINE, SRC_Q, SRC_LINE))
        shift = clb(lambda a, b, c, d: b, True, (SRC_LINE, SRC_Q, SRC_LINE, SRC_LINE))
        isel = tuple(SRC_Q if j == spare else SRC_LINE for j in range(K))
        show = clb(lambda *x, l=l, spare=spare: x[l] ^ x[spare], True, isel)
        # The first one takes a pin from a line that is not under test
        enter = clb(lambda *x, spare=spare: x[spare], True)
        for code in range(32):
            clbs = [enter, shift, shift, show] + [shift0, shift, shift, show] * (N_GROUP - 1)
            cfg = Config(clbs, [[code if i == l else ui(7) for i in range(4)]] * N_GROUP)
            await load(dut, cfg)
            await check_cycles(dut, Fabric(cfg), 40, seed=32 * l + code)


@cocotb.test()
async def test_combinational_chain(dut):
    """All 20 CLBs in one combinational path, from group to group through a line: the parity of ui_in[3:0]."""
    await setup(dut)

    # in3 = the CLB before, in0..in2 = lines 0..2
    clbs = []
    for n in range(N_CLB):
        if n % 4:  # the CLB before is input 0; input 1 and 2 take lines 1 and 2
            clbs.append(clb(lambda a, b, c, d: a ^ b ^ c, isel=(SRC_OUT, SRC_LINE, SRC_LINE, SRC_LINE)))
        else:  # line 3 has CLB 3 of the group before
            clbs.append(clb(lambda a, b, c, d: a ^ d))
    lines = [[ui(0), ui(1), ui(2), ex(4 * g - 1) if g else ui(3)] for g in range(N_GROUP)]
    cfg = Config(clbs, lines)
    model = Fabric(cfg)
    await load(dut, cfg)

    for pins in range(256):
        dut.ui_in.value = pins
        got = await settle(dut)
        assert got == model.outputs(pins), f"ui_in={pins:08b}"
        # 5 groups take ui_in[0] once each, and ui_in[1] and [2] three times each
        assert (got >> 4) & 1 == bin(pins & 0b1111).count("1") & 1


@cocotb.test()
async def test_shift_register(dut):
    """All registers chained through q: a 20-bit shift register."""
    await setup(dut)

    # CLB 0 samples ui_in[0]; CLB n samples q of CLB n-1 (input 1, source q)
    clbs = [clb(lambda a, b, c, d: a, ff_en=True)]
    clbs += [clb(lambda a, b, c, d: b, ff_en=True, isel=(SRC_LINE, SRC_Q, SRC_LINE, SRC_LINE))] * (N_CLB - 1)
    await load(dut, Config(clbs))

    rng = random.Random(42)
    model = 0
    for _ in range(3 * N_CLB):
        assert await settle(dut) == sum((model >> n & 1) << i for i, n in enumerate(PINS))
        bit = rng.getrandbits(1)
        dut.ui_in.value = bit
        await low(dut)
        model = ((model << 1) | bit) & ((1 << N_CLB) - 1)


@cocotb.test()
async def test_ring(dut):
    """The chain wraps around: CLB 0 takes q of CLB 19, so a single 1 goes round every 20 clocks."""
    await setup(dut)

    # CLB 0: q of CLB -1 (= 19), or ui_in[2] to insert the 1. Others: q of CLB n-1
    clbs = [clb(lambda a, b, c, d: a | b, ff_en=True, isel=(SRC_OUT, SRC_LINE, SRC_LINE, SRC_LINE))]
    clbs += [clb(lambda a, b, c, d: b, ff_en=True, isel=(SRC_LINE, SRC_Q, SRC_LINE, SRC_LINE))] * (N_CLB - 1)
    await load(dut, Config(clbs, lines_all=(0, 2, 0, 0)))

    dut.ui_in.value = 1 << 2
    await low(dut)
    dut.ui_in.value = 0
    for t in range(3 * N_CLB):
        assert (await settle(dut) >> 4) & 1 == int(t % N_CLB == N_CLB - 1)
        await low(dut)


@cocotb.test()
async def test_counter(dut):
    """A 4-bit synchronous counter in each group: CLB 4g+k toggles when CLBs 4g..4g+k-1 are all 1."""
    await setup(dut)

    clbs = []
    for n in range(N_CLB):
        k = n % 4
        # in0 = own q; in1..k = q of CLB n-1 .. n-k
        isel = tuple(SRC_Q if j <= k else SRC_LINE for j in range(K))
        clbs.append(clb(lambda a, b, c, d, k=k: a ^ all((b, c, d)[:k]), ff_en=True, isel=isel))
    await load(dut, Config(clbs))

    for count in range(40):
        want = sum((count >> (n % 4) & 1) << i for i, n in enumerate(PINS))
        assert await settle(dut) == want
        await low(dut)


@cocotb.test()
async def test_random_configs(dut):
    """Random LUTs, input selects, lines and registers against the model."""
    await setup(dut)

    rng = random.Random(7)
    for round_ in range(40):
        cfg = Config.rand(rng)
        await load(dut, cfg)
        await check_cycles(dut, Fabric(cfg), 60, seed=round_)


@cocotb.test()
async def test_every_bit(dut):
    """Each LUT, select and register bit on its own, read back through the outputs."""
    await setup(dut)

    # out of CLB 0 and 2 is not an export and not always on a pin: CLB n+1 passes it on
    show = clb(lambda a, b, c, d: a, isel=(SRC_OUT, SRC_LINE, SRC_LINE, SRC_LINE))
    for c in range(4):
        for bit in range(LUT_BITS):
            clbs = []
            for g in range(N_GROUP):
                group = [ZERO] * 4
                group[c] = Clb(lut=1 << bit)
                if c in (0, 2):
                    group[c + 1] = show
                clbs += group
            cfg = Config(clbs, lines_all=(0, 1, 2, 3))
            await load(dut, cfg)
            for pins in range(16):
                dut.ui_in.value = pins
                got = await settle(dut)
                exported = c // 2 == 0  # CLB 1, otherwise CLB 3
                for g in range(N_GROUP):
                    assert got >> (N_GROUP * exported + g) & 1 == (pins == bit), f"CLB {4 * g + c}, bit {bit}"


@cocotb.test()
async def test_write_only_sets(dut):
    """A write adds ones and leaves every other word alone; clearing removes everything."""
    await setup(dut)

    one = [clb(lambda *_: 1)] * N_CLB
    await load(dut, Config())
    assert await settle(dut) == 0
    writes = [w for w in Config(one).writes() if w[1]]
    assert len(writes) == 3 * N_CLB
    seen = 0
    for addr, data in writes:
        await enter_config(dut)
        await write(dut, addr, data)
        await write(dut, addr, 0)
        await leave_config(dut)
        g, w = addr >> 4, addr & 15
        if w % 3 == 0:  # lut[7:0]: the lines are ui_in[0] = 0, so index 0 is in use
            seen |= sum(1 << i for i, n in enumerate(PINS) if n == 4 * g + w // 3)
        assert await settle(dut) == seen, f"after writing {addr:02x}"
    assert seen == 0xFFFF
    await enter_config(dut)
    await write(dut, CLEAR, 0xFF)
    await leave_config(dut)
    assert await settle(dut) == 0


@cocotb.test()
async def test_unused_addresses(dut):
    """Addresses that select nothing write nothing."""
    await setup(dut)

    cfg = Config.rand(random.Random(11))
    await load(dut, cfg)
    used = {a for a, _ in cfg.writes()}
    assert len(used) == N_GROUP * N_WORD + 1 and NO_ADDR not in used
    await enter_config(dut)
    for addr in sorted(set(range(256)) - used):
        if addr & 0xC0 != CLEAR:  # 0x80 to 0xBF all clear
            await write(dut, addr, 0xFF)
    await leave_config(dut)
    await check_cycles(dut, Fabric(cfg), 60, seed=3)


@cocotb.test()
async def test_reset(dut):
    """A reset clears the user registers and keeps the configuration, without a clock or with the null address."""
    await setup(dut)

    await load(dut, Config([clb(lambda *_: 1, ff_en=True)] * N_CLB))
    assert await settle(dut) == 0, "registers hold 0 until the first clock"
    await low(dut)
    assert await settle(dut) == 0xFFFF

    # Short pulse while clk is low, whatever is on the pins
    dut.uio_in.value = CLEAR
    dut.ui_in.value = 0xFF
    dut.rst_n.value = 0
    await Timer(1, units="us")
    dut.rst_n.value = 1
    dut.uio_in.value = NO_ADDR
    assert await settle(dut) == 0
    await low(dut)
    assert await settle(dut) == 0xFFFF, "the pulse must not write"

    # Several clocks with the null address
    await enter_config(dut)
    for _ in range(5):
        await low(dut)
    await leave_config(dut)
    assert await settle(dut) == 0
    await low(dut)
    assert await settle(dut) == 0xFFFF
