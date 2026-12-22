# SPDX-FileCopyrightText: © 2026 Samuel Darrall
# SPDX-License-Identifier: Apache-2.0

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, Timer

# Must match src/project.sv and src/tlablab_ufpga_clb.sv
N_ROW = 19
N_CLB = 3 * N_ROW
N_OUT = 16
K = 4
LUT_BITS = 1 << K
CFG_BITS = 25
NO_ADDR = 0xFF  # selects no config word

# LUT input sources (isel values)
SRC_UI = 0  # ui_in[2j]
SRC_UI1 = 1  # ui_in[2j + 1]
SRC_OUT = 2  # out of CLB n-1-j if in the same group of four, else q of CLB (n-1-j) % 57
SRC_Q = 3  # q of CLB (n-j) % 57


# ------------------------------------------------------------------------------
# Bitstream helpers
# ------------------------------------------------------------------------------
def lut_init(func):
    """Truth table for func(in0, in1, in2, in3) -> bool."""
    init = 0
    for idx in range(LUT_BITS):
        bits = [(idx >> b) & 1 for b in range(K)]
        if func(*bits):
            init |= 1 << idx
    return init


def clb_cfg(func, ff_en=False, isel=(SRC_UI,) * K):
    """One CLB's 25 configuration bits: {isel[7:0], ff_en, lut[15:0]}."""
    sel = sum(s << (2 * j) for j, s in enumerate(isel))
    return (sel << (LUT_BITS + 1)) | (int(ff_en) << LUT_BITS) | lut_init(func)


def address(n, word):
    """uio_in value that selects a config word of CLB n."""
    col, row = divmod(n, N_ROW)
    if row < 16:
        return (row << 4) | (word << 2) | col
    return (col << 6) | ((row - 16) << 4) | (word << 2) | 3


def words(cfg):
    """The three (word, data) writes for one CLB."""
    lut, ff_en, isel = cfg & 0xFFFF, (cfg >> 16) & 1, cfg >> 17
    nib = [(lut >> (4 * i)) & 0xF for i in range(4)]
    swapped = ((isel & 0x55) << 1) | ((isel >> 1) & 0x55)
    return [(0, (nib[2] << 4) | nib[0]), (3 if ff_en else 1, (nib[3] << 4) | nib[1]), (2, swapped)]


class Fabric:
    """Reference model of the configured fabric."""

    def __init__(self, cfgs):
        assert len(cfgs) == N_CLB
        self.lut = [c & 0xFFFF for c in cfgs]
        self.ff_en = [(c >> LUT_BITS) & 1 for c in cfgs]
        self.isel = [[(c >> (LUT_BITS + 1 + 2 * j)) & 3 for j in range(K)] for c in cfgs]
        self.q = [0] * N_CLB

    def _eval(self, ui):
        out, lut_out = [0] * N_CLB, [0] * N_CLB
        for n in range(N_CLB):  # combinational paths only go up in n, within a group
            idx = 0
            for j in range(K):
                s, m = self.isel[n][j], n - 1 - j
                if s in (SRC_UI, SRC_UI1):
                    v = (ui >> (2 * j + s)) & 1
                elif s == SRC_OUT:
                    v = out[m] if m >= 0 and m // 4 == n // 4 else self.q[m % N_CLB]
                else:
                    v = self.q[(n - j) % N_CLB]
                idx |= v << j
            lut_out[n] = (self.lut[n] >> idx) & 1
            out[n] = self.q[n] if self.ff_en[n] else lut_out[n]
        return out, lut_out

    def outputs(self, ui):
        out, _ = self._eval(ui)
        pins = [out[4 * g + 3] for g in range(14)] + [out[56], self.q[56]]
        return sum(v << i for i, v in enumerate(pins))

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


async def write_clb(dut, n, cfg):
    for word, data in words(cfg):
        await write(dut, address(n, word), data)


async def leave_config(dut, ui=0):
    await low(dut)
    dut.uio_in.value = NO_ADDR
    dut.ui_in.value = ui
    dut.rst_n.value = 1


async def load(dut, cfgs):
    """Configure every CLB (cfgs[n] for CLB n), then run."""
    assert len(cfgs) == N_CLB
    await enter_config(dut)
    for n, cfg in enumerate(cfgs):
        await write_clb(dut, n, cfg)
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
            # CLBs with an even number take the source under test, the others a pin, so chains stay readable
            cfgs = []
            for n in range(N_CLB):
                s = src if n % 2 == 1 or n == N_CLB - 1 else SRC_UI
                cfgs.append(clb_cfg(lambda *x, j=j: x[j], isel=(s,) * K))
            await load(dut, cfgs)
            model = Fabric(cfgs)
            await check_cycles(dut, model, 24, seed=16 * j + src)


@cocotb.test()
async def test_combinational_chain(dut):
    """Each group chains its 4 CLBs combinationally: parity of ui_in[0] and ui_in[2] and their neighbours."""
    await setup(dut)

    first = clb_cfg(lambda a, b, c, d: a ^ b ^ c ^ d)
    chain = clb_cfg(lambda a, b, c, d: a ^ b ^ c ^ d, isel=(SRC_OUT, SRC_UI1, SRC_UI, SRC_UI1))
    cfgs = [first if n % 4 == 0 else chain for n in range(N_CLB)]
    model = Fabric(cfgs)
    await load(dut, cfgs)

    for ui in range(256):
        dut.ui_in.value = ui
        assert await settle(dut) & 0x7FFF == model.outputs(ui) & 0x7FFF, f"ui_in={ui:08b}"
        # Three CLBs each add ui_in[3], [4], [7]; the first one ui_in[0], [2], [4], [6]
        expect = bin(ui & 0b11001101).count("1") & 1
        assert (outputs(dut) >> 3) & 1 == expect


@cocotb.test()
async def test_shift_register(dut):
    """All 57 registers chained through q: a 57-bit shift register across all three columns."""
    await setup(dut)

    # CLB 0 samples ui_in[0]; CLB n samples q of CLB n-1 (input 1, source q)
    cfgs = [clb_cfg(lambda a, b, c, d: a, ff_en=True)]
    cfgs += [clb_cfg(lambda a, b, c, d: b, ff_en=True, isel=(SRC_UI, SRC_Q, SRC_UI, SRC_UI))] * (N_CLB - 1)
    await load(dut, cfgs)

    rng = random.Random(42)
    model = 0
    for _ in range(3 * N_CLB):
        got = await settle(dut)
        for g in range(14):
            assert (got >> g) & 1 == (model >> (4 * g + 3)) & 1
        assert (got >> 14) == 3 * ((model >> 56) & 1)
        bit = rng.getrandbits(1)
        dut.ui_in.value = bit
        await low(dut)
        model = ((model << 1) | bit) & ((1 << N_CLB) - 1)


@cocotb.test()
async def test_ring(dut):
    """The chain wraps around: CLB 0 takes q of CLB 56, so a single 1 goes round every 57 clocks."""
    await setup(dut)

    # CLB 0: out of CLB -1 (= q of CLB 56), or ui_in[2] to insert the 1. Others: q of CLB n-1
    cfgs = [clb_cfg(lambda a, b, c, d: a | b, ff_en=True, isel=(SRC_OUT, SRC_UI, SRC_UI, SRC_UI))]
    cfgs += [clb_cfg(lambda a, b, c, d: b, ff_en=True, isel=(SRC_UI, SRC_Q, SRC_UI, SRC_UI))] * (N_CLB - 1)
    await load(dut, cfgs)

    dut.ui_in.value = 1 << 2
    await low(dut)
    dut.ui_in.value = 0
    for t in range(3 * N_CLB):
        assert (await settle(dut) >> 15) == int(t % N_CLB == N_CLB - 1)
        await low(dut)


@cocotb.test()
async def test_counter(dut):
    """4-bit synchronous counters all along the chain: CLB 4g+k toggles when CLBs 4g..4g+k-1 are all 1."""
    await setup(dut)

    cfgs = []
    for n in range(N_CLB):
        k = n % 4
        # in0 = own q; in1..k = q of CLB n-1 .. n-k
        isel = tuple(SRC_Q if j <= k else SRC_UI for j in range(K))
        cfgs.append(clb_cfg(lambda a, b, c, d, k=k: a ^ all((b, c, d)[:k]), ff_en=True, isel=isel))
    await load(dut, cfgs)

    for count in range(40):
        got = await settle(dut)
        assert got & 0x3FFF == (0x3FFF if (count >> 3) & 1 else 0)
        assert got >> 14 == 3 * (count & 1)
        await low(dut)


@cocotb.test()
async def test_random_configs(dut):
    """Random LUTs, input selects and registers against the model."""
    await setup(dut)

    rng = random.Random(7)
    for round_ in range(12):
        cfgs = [rng.getrandbits(CFG_BITS) for _ in range(N_CLB)]
        await load(dut, cfgs)
        await check_cycles(dut, Fabric(cfgs), 60, seed=round_)


@cocotb.test()
async def test_write_one_clb(dut):
    """Writing one CLB leaves every other CLB's configuration untouched, for each of the 57 addresses."""
    await setup(dut)

    # out of CLB n reaches its group's output through the last CLB of the group, which ORs its three predecessors
    zero = clb_cfg(lambda *_: 0)
    last = clb_cfg(lambda a, b, c, d: a | b | c, isel=(SRC_OUT,) * K)
    one = clb_cfg(lambda *_: 1)
    base = [last if n % 4 == 3 else zero for n in range(N_CLB)]
    await load(dut, base)
    assert await settle(dut) & 0x7FFF == 0

    for n in range(N_CLB):
        await enter_config(dut)
        await write_clb(dut, n, one)
        await leave_config(dut)
        assert await settle(dut) & 0x7FFF == 1 << (n // 4), f"after writing CLB {n}"
        await enter_config(dut)
        await write_clb(dut, n, base[n])
        await leave_config(dut)
        assert await settle(dut) & 0x7FFF == 0, f"after restoring CLB {n}"


@cocotb.test()
async def test_unused_addresses(dut):
    """Addresses that select no CLB write nothing."""
    await setup(dut)

    rng = random.Random(11)
    cfgs = [rng.getrandbits(CFG_BITS) for _ in range(N_CLB)]
    await load(dut, cfgs)
    used = {address(n, w) for n in range(N_CLB) for w in range(4)}
    assert len(used) == 4 * N_CLB and NO_ADDR not in used
    await enter_config(dut)
    for addr in sorted(set(range(256)) - used):
        await write(dut, addr, rng.getrandbits(8))
    await leave_config(dut)
    await check_cycles(dut, Fabric(cfgs), 60, seed=3)


@cocotb.test()
async def test_reset(dut):
    """A reset clears the user registers and keeps the configuration, without a clock or with the null address."""
    await setup(dut)

    cfgs = [clb_cfg(lambda *_: 1, ff_en=True)] * N_CLB
    await load(dut, cfgs)
    assert await settle(dut) == 0, "registers hold 0 until the first clock"
    await low(dut)
    assert await settle(dut) == 0xFFFF

    # Short pulse while clk is low, whatever is on the pins
    dut.uio_in.value = address(3, 0)
    dut.ui_in.value = 0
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
