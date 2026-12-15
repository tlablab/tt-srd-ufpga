# SPDX-FileCopyrightText: © 2026 Samuel Darrall
# SPDX-License-Identifier: Apache-2.0

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge, Timer

# Must match src/project.sv and src/tlablab_ufpga_clb.sv
N_CLB = 8
K = 4
LUT_BITS = 1 << K
CFG_BITS = LUT_BITS + 1

CFG_EN = 1 << 0  # uio_in[0]
CFG_DATA = 1 << 1  # uio_in[1]
CFG_OUT = 1 << 2  # uio_out[2]
CFG_WE = 1 << 3  # uio_in[3]
CFG_ADDR_SHIFT = 4  # uio_in[6:4]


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


def clb_cfg(func, ff_en=False):
    """One CLB's 17-bit configuration frame."""
    return (int(ff_en) << LUT_BITS) | lut_init(func)


def cfg_out(dut):
    """CFG_OUT, reading X (frame register not loaded yet) as 0."""
    return dut.uio_out.value.binstr[7 - 2] == "1"


async def shift_frame(dut, frame):
    """Shift a 17-bit frame into the frame register, MSB first."""
    for n in reversed(range(CFG_BITS)):
        await FallingEdge(dut.clk)
        dut.uio_in.value = CFG_EN | (CFG_DATA if (frame >> n) & 1 else 0)


async def write_frame(dut, addr):
    """Write the frame register into CLB addr, then give the idle clock."""
    await FallingEdge(dut.clk)
    dut.uio_in.value = CFG_EN | CFG_WE | (addr << CFG_ADDR_SHIFT)
    await FallingEdge(dut.clk)
    dut.uio_in.value = CFG_EN  # idle: the latch closes on this clock


async def load_clb(dut, addr, frame):
    await shift_frame(dut, frame)
    await write_frame(dut, addr)


async def load(dut, frames):
    """Configure every CLB (frames[i] for CLB i), then leave config mode."""
    assert len(frames) == N_CLB
    for addr, frame in enumerate(frames):
        await load_clb(dut, addr, frame)
    await FallingEdge(dut.clk)
    dut.uio_in.value = 0


async def reset(dut):
    """Pulse rst_n. Clears the user registers; configuration is not reset."""
    await FallingEdge(dut.clk)
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 2)
    await FallingEdge(dut.clk)
    dut.rst_n.value = 1


async def setup(dut):
    clock = Clock(dut.clk, 10, units="us")
    cocotb.start_soon(clock.start())

    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 1
    await reset(dut)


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
async def test_combinational(dut):
    """Each CLB gets a different combinational function of its 3 pin inputs."""
    await setup(dut)

    funcs = [
        lambda a, b, c, q: a & b,
        lambda a, b, c, q: a | b,
        lambda a, b, c, q: a ^ b,
        lambda a, b, c, q: 1 - a,
        lambda a, b, c, q: (a & b) | (b & c) | (a & c),  # majority
        lambda a, b, c, q: a ^ b ^ c,
        lambda a, b, c, q: b if a else c,  # mux
        lambda a, b, c, q: 1 - (a & b & c),
    ]
    await load(dut, [clb_cfg(f) for f in funcs])
    await reset(dut)  # clear registers that sampled the undefined power-up config

    for ui in range(256):
        dut.ui_in.value = ui
        await Timer(1, units="us")
        expected = 0
        for i, f in enumerate(funcs):
            a, b, c = (ui >> i) & 1, (ui >> ((i + 1) % 8)) & 1, (ui >> ((i + 2) % 8)) & 1
            expected |= (f(a, b, c, 0) & 1) << i
        assert int(dut.uo_out.value) == expected, f"ui_in={ui:08b}"


@cocotb.test()
async def test_write_one_clb(dut):
    """Writing one CLB leaves every other CLB's configuration untouched."""
    await setup(dut)

    zero = clb_cfg(lambda a, b, c, q: 0)
    one = clb_cfg(lambda a, b, c, q: 1)
    await load(dut, [zero] * N_CLB)
    await reset(dut)
    assert int(dut.uo_out.value) == 0

    for addr in range(N_CLB):
        await FallingEdge(dut.clk)
        await load_clb(dut, addr, one)
        await FallingEdge(dut.clk)
        dut.uio_in.value = 0
        await Timer(1, units="us")
        assert int(dut.uo_out.value) == (1 << (addr + 1)) - 1, f"after writing CLB {addr}"


@cocotb.test()
async def test_shift_ignored_after_write(dut):
    """Data shifted on the clock after a write is dropped (latch hold protection)."""
    await setup(dut)

    one = clb_cfg(lambda a, b, c, q: 1)
    await load(dut, [clb_cfg(lambda a, b, c, q: 0)] * N_CLB)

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
async def test_shift_register(dut):
    """Registered CLBs chained through the q ring form an 8-bit shift register."""
    await setup(dut)

    frames = [clb_cfg(lambda a, b, c, q: a, ff_en=True)]  # CLB0 samples ui_in[0]
    frames += [clb_cfg(lambda a, b, c, q: q, ff_en=True)] * (N_CLB - 1)  # others take q[i-1]
    await load(dut, frames)
    # Config is undefined at power-up, so the registers may have captured
    # garbage before it was loaded: reset them now.
    await reset(dut)
    assert int(dut.uo_out.value) == 0

    random.seed(42)
    model = 0
    for _ in range(64):
        bit = random.getrandbits(1)
        dut.ui_in.value = bit
        await FallingEdge(dut.clk)
        model = ((model << 1) | bit) & 0xFF
        assert int(dut.uo_out.value) == model

    # Reset clears the user registers but leaves the configuration intact
    dut.rst_n.value = 0
    await FallingEdge(dut.clk)
    assert int(dut.uo_out.value) == 0
    dut.rst_n.value = 1
    dut.ui_in.value = 1
    await FallingEdge(dut.clk)
    assert int(dut.uo_out.value) == 1


@cocotb.test()
async def test_registers_hold_during_config(dut):
    """User registers must not clock while CFG_EN is high."""
    await setup(dut)

    # Registered constant 0 everywhere, then clear the registers
    await load(dut, [clb_cfg(lambda a, b, c, q: 0, ff_en=True)] * N_CLB)
    await reset(dut)
    assert int(dut.uo_out.value) == 0

    # Load registered constant 1: registers must stay 0 for the whole load
    await load(dut, [clb_cfg(lambda a, b, c, q: 1, ff_en=True)] * N_CLB)
    # The first clock after CFG_EN drops loads the registers
    assert int(dut.uo_out.value) == 0
    await FallingEdge(dut.clk)
    assert int(dut.uo_out.value) == 0xFF
