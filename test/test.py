# SPDX-FileCopyrightText: © 2026 Samuel Darrall
# SPDX-License-Identifier: Apache-2.0

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge, Timer

# Must match src/project.sv, src/tlablab_ufpga_tile.sv and src/tlablab_ufpga_clb.sv
N_CLB = 12
K = 4
LUT_BITS = 1 << K
CFG_BITS = 25
OSEL_ADDR = N_CLB
CLEAR_ADDR = 15

CFG_EN = 1 << 0  # uio_in[0]
CFG_DATA = 1 << 1  # uio_in[1]
CFG_OUT = 1 << 2  # uio_out[2]
CFG_WE = 1 << 3  # uio_in[3]
CFG_ADDR_SHIFT = 4  # uio_in[7:4]

# LUT input sources (isel values)
SRC_UI = 0  # ui_in[(n + j) % 8]
SRC_UI4 = 1  # ui_in[(n + j + 4) % 8]
SRC_OUT = 2  # out of CLB n-1-j if in the same tile, else q of CLB (n-1-j) % 12
SRC_Q = 3  # q of CLB (n - j) % 12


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
    """One CLB's 25-bit configuration frame."""
    sel = sum(s << (2 * j) for j, s in enumerate(isel))
    return (sel << (LUT_BITS + 1)) | (int(ff_en) << LUT_BITS) | lut_init(func)


class Fabric:
    """Reference model of the configured fabric."""

    def __init__(self, frames, osel=0):
        assert len(frames) == N_CLB
        self.lut = [f & 0xFFFF for f in frames]
        self.ff_en = [(f >> LUT_BITS) & 1 for f in frames]
        self.isel = [[(f >> (LUT_BITS + 1 + 2 * j)) & 3 for j in range(K)] for f in frames]
        self.osel = osel
        self.q = [0] * N_CLB

    def _eval(self, ui):
        out, lut_out = [0] * N_CLB, [0] * N_CLB
        for n in range(N_CLB):  # combinational paths only go up in n, within a tile
            idx = 0
            for j in range(K):
                s = self.isel[n][j]
                if s == SRC_UI:
                    v = (ui >> ((n + j) % 8)) & 1
                elif s == SRC_UI4:
                    v = (ui >> ((n + j + 4) % 8)) & 1
                elif s == SRC_OUT:
                    m = n - 1 - j
                    same_tile = m >= 0 and m // 4 == n // 4
                    v = out[m] if same_tile else self.q[m % N_CLB]
                else:
                    v = self.q[(n - j) % N_CLB]
                idx |= v << j
            lut_out[n] = (self.lut[n] >> idx) & 1
            out[n] = self.q[n] if self.ff_en[n] else lut_out[n]
        return out, lut_out

    def uo_out(self, ui):
        out, _ = self._eval(ui)
        return sum((out[i + 4] if (self.osel >> i) & 1 else out[i]) << i for i in range(8))

    def clock(self, ui):
        _, self.q = self._eval(ui)


def cfg_out(dut):
    """CFG_OUT, reading X (frame register not loaded yet) as 0."""
    return dut.uio_out.value.binstr[7 - 2] == "1"


async def shift_frame(dut, frame):
    """Shift a 25-bit frame into the frame register, MSB first."""
    for n in reversed(range(CFG_BITS)):
        await FallingEdge(dut.clk)
        dut.uio_in.value = CFG_EN | (CFG_DATA if (frame >> n) & 1 else 0)


async def write_frame(dut, addr):
    """Write the frame register to frame addr, then give the idle clock."""
    await FallingEdge(dut.clk)
    dut.uio_in.value = CFG_EN | CFG_WE | (addr << CFG_ADDR_SHIFT)
    await FallingEdge(dut.clk)
    dut.uio_in.value = CFG_EN  # idle: the latch closes on this clock


async def load_frame(dut, addr, frame):
    await shift_frame(dut, frame)
    await write_frame(dut, addr)


async def load(dut, frames, osel=0):
    """Configure every CLB (frames[i] for CLB i) and the output select, then
    leave config mode."""
    assert len(frames) == N_CLB
    for addr, frame in enumerate(frames):
        await load_frame(dut, addr, frame)
    await load_frame(dut, OSEL_ADDR, osel)
    await FallingEdge(dut.clk)
    dut.uio_in.value = 0


async def reset(dut):
    """Pulse rst_n with CFG_EN low: clears the user registers only."""
    await FallingEdge(dut.clk)
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 2)
    await FallingEdge(dut.clk)
    dut.rst_n.value = 1


async def clear(dut):
    """Write to the clear address: clears the configuration. Then reset the user registers."""
    await write_frame(dut, CLEAR_ADDR)
    await reset(dut)


async def setup(dut):
    clock = Clock(dut.clk, 10, units="us")
    cocotb.start_soon(clock.start())

    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 1
    await clear(dut)


async def check_cycles(dut, model, cycles, seed):
    """Drive random ui_in for some clocks, checking uo_out against the model."""
    rng = random.Random(seed)
    for cycle in range(cycles):
        ui = rng.getrandbits(8)
        dut.ui_in.value = ui
        await Timer(1, units="us")
        assert int(dut.uo_out.value) == model.uo_out(ui), f"cycle {cycle}, ui_in={ui:08b}"
        await FallingEdge(dut.clk)
        model.clock(ui)


# ------------------------------------------------------------------------------
# Tests
# ------------------------------------------------------------------------------
@cocotb.test()
async def test_io_enables(dut):
    await setup(dut)
    assert int(dut.uio_oe.value) == CFG_OUT


@cocotb.test()
async def test_frame_register_scan(dut):
    """CFG_OUT shows the frame register's MSB, so the shift chain can be checked."""
    await setup(dut)

    random.seed(1234)
    first = random.getrandbits(CFG_BITS)
    second = random.getrandbits(CFG_BITS)
    await shift_frame(dut, first)

    # Shifting the next frame in pushes the previous one out, MSB first
    seen = 0
    for n in reversed(range(CFG_BITS)):
        await FallingEdge(dut.clk)
        seen = (seen << 1) | cfg_out(dut)
        dut.uio_in.value = CFG_EN | (CFG_DATA if (second >> n) & 1 else 0)
    assert seen == first


@cocotb.test()
async def test_clear(dut):
    """A write to the clear address clears the configuration; rst_n does not."""
    await setup(dut)

    # After clearing, every LUT outputs 0
    for ui in (0x00, 0xFF, 0x5A):
        dut.ui_in.value = ui
        await Timer(1, units="us")
        assert int(dut.uo_out.value) == 0

    one = clb_cfg(lambda *_: 1)
    await load(dut, [one] * N_CLB)
    await Timer(1, units="us")
    assert int(dut.uo_out.value) == 0xFF

    await reset(dut)
    assert int(dut.uo_out.value) == 0xFF, "a plain reset must keep the configuration"

    await clear(dut)
    assert int(dut.uo_out.value) == 0


@cocotb.test()
async def test_input_select(dut):
    """Each CLB passes one input through; check every source of every input."""
    await setup(dut)

    for j in range(K):
        for src in (SRC_UI, SRC_UI4):
            frames = [clb_cfg(lambda *x, j=j: x[j], isel=(src,) * K)] * N_CLB
            await load(dut, frames)
            model = Fabric(frames)
            for osel in (0x00, 0xFF):
                await load_frame(dut, OSEL_ADDR, osel)
                await FallingEdge(dut.clk)
                dut.uio_in.value = 0
                model.osel = osel
                for ui in range(0, 256, 7):
                    dut.ui_in.value = ui
                    await Timer(1, units="us")
                    assert int(dut.uo_out.value) == model.uo_out(ui), f"in{j} src{src} osel={osel:02x} ui_in={ui:08b}"


@cocotb.test()
async def test_combinational_chain(dut):
    """Each tile chains its 4 CLBs combinationally into a 5-input AND."""
    await setup(dut)

    # First CLB of a tile: in0 & in1; the others: out of the previous CLB & in1
    first = clb_cfg(lambda a, b, c, d: a & b)
    chain = clb_cfg(lambda a, b, c, d: a & b, isel=(SRC_OUT, SRC_UI, SRC_UI, SRC_UI))
    frames = [first, chain, chain, chain] * 3
    model = Fabric(frames, osel=0xF0)  # uo_out[7:4] = CLBs 11..8
    await load(dut, frames, osel=0xF0)
    await reset(dut)

    for ui in range(256):
        dut.ui_in.value = ui
        await Timer(1, units="us")
        got = int(dut.uo_out.value)
        assert got == model.uo_out(ui), f"ui_in={ui:08b}"
        # CLB 3 = AND of ui_in[4:0]; CLB 11 = the same (tile 2 starts at ui_in[0] again)
        assert (got >> 3) & 1 == int(ui & 0x1F == 0x1F)
        assert (got >> 7) & 1 == int(ui & 0x1F == 0x1F)


@cocotb.test()
async def test_shift_register(dut):
    """Registered CLBs chained through q form a 12-bit shift register."""
    await setup(dut)

    # CLB0 samples ui_in[0]; CLB n samples q of CLB n-1 (input 1, source q)
    frames = [clb_cfg(lambda a, b, c, d: a, ff_en=True)]
    frames += [clb_cfg(lambda a, b, c, d: b, ff_en=True, isel=(SRC_UI, SRC_Q, SRC_UI, SRC_UI))] * (N_CLB - 1)
    await load(dut, frames)
    await reset(dut)
    assert int(dut.uo_out.value) == 0

    rng = random.Random(42)
    model = 0
    for _ in range(48):
        # Look at both halves; the registers hold while CFG_EN is high
        for osel in (0x00, 0xFF):
            await load_frame(dut, OSEL_ADDR, osel)
            await Timer(1, units="us")
            assert int(dut.uo_out.value) == (model >> (4 if osel else 0)) & 0xFF
        bit = rng.getrandbits(1)
        dut.ui_in.value = bit
        dut.uio_in.value = 0
        await FallingEdge(dut.clk)  # one shift
        dut.uio_in.value = CFG_EN
        model = ((model << 1) | bit) & 0xFFF


@cocotb.test()
async def test_counter(dut):
    """A 4-bit synchronous counter: CLB n toggles when CLBs 0..n-1 are all 1."""
    await setup(dut)

    frames = []
    for n in range(4):
        # in0 = own q; in1..n = q of CLB n-1 .. (sources: SRC_Q of input j is CLB n-j)
        isel = tuple(SRC_Q if j <= n else SRC_UI for j in range(K))
        frames.append(clb_cfg(lambda a, b, c, d, n=n: a ^ all((b, c, d)[: n]), ff_en=True, isel=isel))
    frames += [clb_cfg(lambda *_: 0)] * (N_CLB - 4)
    await load(dut, frames)
    await reset(dut)

    for count in range(40):
        assert int(dut.uo_out.value) & 0xF == count % 16
        await FallingEdge(dut.clk)


@cocotb.test()
async def test_random_configs(dut):
    """Random LUTs, input selects, registers and output selects against the model."""
    await setup(dut)

    rng = random.Random(7)
    for round_ in range(4):
        frames = [rng.getrandbits(CFG_BITS) for _ in range(N_CLB)]
        osel = rng.getrandbits(8)
        await load(dut, frames, osel)
        await reset(dut)
        await check_cycles(dut, Fabric(frames, osel), 60, seed=round_)


@cocotb.test()
async def test_write_one_clb(dut):
    """Writing one CLB leaves every other CLB's configuration untouched."""
    await setup(dut)

    one = clb_cfg(lambda *_: 1)
    for addr in range(N_CLB):
        await load_frame(dut, addr, one)
        for osel in (0x00, 0xFF):
            await load_frame(dut, OSEL_ADDR, osel)
            await FallingEdge(dut.clk)
            dut.uio_in.value = 0
            await Timer(1, units="us")
            written = (1 << (addr + 1)) - 1
            assert int(dut.uo_out.value) == (written >> (4 if osel else 0)) & 0xFF, f"after writing CLB {addr}"

    # Addresses 13 and 14 write nothing
    for addr in (13, 14):
        await load_frame(dut, addr, 0)
    await load_frame(dut, OSEL_ADDR, 0xF0)
    await FallingEdge(dut.clk)
    dut.uio_in.value = 0
    await Timer(1, units="us")
    assert int(dut.uo_out.value) == 0xFF


@cocotb.test()
async def test_shift_ignored_after_write(dut):
    """Data shifted on the clock after a write is dropped (latch hold protection)."""
    await setup(dut)

    one = clb_cfg(lambda *_: 1)

    # Write CLB0 with all-ones, then immediately try to shift a 0 in
    await shift_frame(dut, one)
    await FallingEdge(dut.clk)
    dut.uio_in.value = CFG_EN | CFG_WE
    await FallingEdge(dut.clk)
    dut.uio_in.value = CFG_EN  # this shift must be ignored
    await FallingEdge(dut.clk)
    dut.uio_in.value = 0
    await Timer(1, units="us")
    assert int(dut.uo_out.value) & 1 == 1

    # The frame register still holds exactly the frame that was written
    seen = 0
    for _ in range(CFG_BITS):
        await FallingEdge(dut.clk)
        seen = (seen << 1) | cfg_out(dut)
        dut.uio_in.value = CFG_EN
    assert seen == one


@cocotb.test()
async def test_registers_hold_during_config(dut):
    """User registers must not clock while CFG_EN is high."""
    await setup(dut)

    # Registered constant 0 everywhere, then clear the registers
    await load(dut, [clb_cfg(lambda *_: 0, ff_en=True)] * N_CLB)
    await reset(dut)
    assert int(dut.uo_out.value) == 0

    # Load registered constant 1: registers must stay 0 for the whole load
    await load(dut, [clb_cfg(lambda *_: 1, ff_en=True)] * N_CLB)
    # The first clock after CFG_EN drops loads the registers
    assert int(dut.uo_out.value) == 0
    await FallingEdge(dut.clk)
    assert int(dut.uo_out.value) == 0xFF
