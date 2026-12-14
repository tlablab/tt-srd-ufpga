# SPDX-FileCopyrightText: © 2026 Samuel Darrall
# SPDX-License-Identifier: Apache-2.0

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge, Timer

# Must match src/project.sv and src/fpga_clb.sv
N_CLB = 8
K = 4
LUT_BITS = 1 << K
CFG_BITS = LUT_BITS + 1
CHAIN_BITS = N_CLB * CFG_BITS

CFG_EN = 1 << 0  # uio_in[0]
CFG_DATA = 1 << 1  # uio_in[1]
CFG_OUT = 1 << 2  # uio_out[2]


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
    return (int(ff_en) << LUT_BITS) | lut_init(func)


def bitstream(clb_cfgs):
    """Pack per-CLB config words (CLB 0 first) into one chain word."""
    assert len(clb_cfgs) == N_CLB
    bs = 0
    for i, word in enumerate(clb_cfgs):
        bs |= word << (i * CFG_BITS)
    return bs


async def load(dut, bs):
    """Shift a bitstream in MSB-first. Returns the bits shifted out (old contents)."""
    old = 0
    for n in reversed(range(CHAIN_BITS)):
        await FallingEdge(dut.clk)
        # binstr is MSB-first; the chain is X until loaded the first time
        old = (old << 1) | (dut.uio_out.value.binstr[7 - 2] == "1")
        dut.uio_in.value = CFG_EN | (CFG_DATA if (bs >> n) & 1 else 0)
    await FallingEdge(dut.clk)
    dut.uio_in.value = 0
    return old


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
    await load(dut, bitstream([clb_cfg(f) for f in funcs]))
    await reset(dut)  # clear registers that sampled the undefined power-up config

    for ui in list(range(256)):
        dut.ui_in.value = ui
        await Timer(1, units="us")
        expected = 0
        for i, f in enumerate(funcs):
            a, b, c = (ui >> i) & 1, (ui >> ((i + 1) % 8)) & 1, (ui >> ((i + 2) % 8)) & 1
            expected |= (f(a, b, c, 0) & 1) << i
        assert int(dut.uo_out.value) == expected, f"ui_in={ui:08b}"


@cocotb.test()
async def test_readback(dut):
    """Bits shifted out of the chain are exactly what was shifted in before."""
    await setup(dut)

    random.seed(1234)
    first = random.getrandbits(CHAIN_BITS)
    second = random.getrandbits(CHAIN_BITS)
    await load(dut, first)
    assert await load(dut, second) == first
    assert await load(dut, 0) == second


@cocotb.test()
async def test_shift_register(dut):
    """Registered CLBs chained through the q ring form an 8-bit shift register."""
    await setup(dut)

    cfgs = [clb_cfg(lambda a, b, c, q: a, ff_en=True)]  # CLB0 samples ui_in[0]
    cfgs += [clb_cfg(lambda a, b, c, q: q, ff_en=True)] * (N_CLB - 1)  # others take q[i-1]
    await load(dut, bitstream(cfgs))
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
    """User registers must not clock while cfg_en is high."""
    await setup(dut)

    # Registered constant 0 everywhere, then clear the registers
    await load(dut, bitstream([clb_cfg(lambda a, b, c, q: 0, ff_en=True)] * N_CLB))
    await reset(dut)
    assert int(dut.uo_out.value) == 0

    # Load registered constant 1: registers must stay 0 for the whole load
    await load(dut, bitstream([clb_cfg(lambda a, b, c, q: 1, ff_en=True)] * N_CLB))
    # The first clock after cfg_en drops loads the registers
    assert int(dut.uo_out.value) == 0
    await FallingEdge(dut.clk)
    assert int(dut.uo_out.value) == 0xFF
