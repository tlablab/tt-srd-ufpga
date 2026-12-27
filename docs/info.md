<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

uFPGA is a micro FPGA with 20 configurable logic blocks (CLBs) in one tile, built only from the standard cells of the
PDK. The CLBs are in groups of four, and the groups are five copies of one hard macro. Each CLB has a 4-input lookup
table (LUT4) with a programmable source on each input, followed by an optional register.

The CLBs are numbered *n* = 0 to 19, so the groups are CLBs 0-3, 4-7 and so on. Each group has four lines that bring in
signals from outside. A line carries any input pin, or any of the 10 exports: every group exports the outputs of its
second and fourth CLB. LUT input j of CLB *n* picks one of four sources:

| `isel` | Source |
| --- | --- |
| 0 | register of CLB *(n - j) mod 20*: input 0 sees the CLB's own register, input 1 the previous CLB's |
| 1 | output of CLB *n-1-j* if it is in the same group (combinational if that CLB is), otherwise the register of CLB *(n-1-j) mod 20* |
| 2 | line *(j+1) mod 4* of the group |
| 3 | line *j* of the group |

Each line has a 5-bit code, `lsel`:

| `lsel` | The line carries |
| --- | --- |
| 0-7 | `ui_in[lsel]` |
| 8-12 | output of CLB 3, 7, 11, 15, 19 |
| 13-17 | output of CLB 1, 5, 9, 13, 17 |

(18-31 are the same as 16 and 17: only the lowest bit counts.)

Exports can be combinational, so a configuration can make a combinational loop. uFPGA Studio never does; take care when
writing a configuration by hand.

16 of the CLB outputs are on pins:

| Pins | Show the outputs of CLBs |
| --- | --- |
| `uo_out[0]` to `uo_out[7]` | 3, 7, 11, 15, 19, 1, 5, 9 |
| `uio_out[0]` to `uio_out[7]` | 13, 17, 0, 2, 4, 6, 8, 10 |

## How to test

`rst_n` selects the mode. While it is high the fabric runs and all `uio` pins are outputs. While it is low the CLB
registers are held at 0, `uio` is the configuration address (an input), `ui_in` is the data, and every high phase of
`clk` writes the addressed 8-bit word. So stop driving `uio` before raising `rst_n`.

For each write:

1. With `clk` low, set the address on `uio_in` and the data on `ui_in`.
2. Raise `clk`, then lower it. Keep the address and data stable until at least 5 ns after `clk` is low again.

The configuration is undefined at power-up, and a write can only set bits, not clear them. So start with a write to
address 0x80, which clears everything. The address of a word is `{0, group[2:0], word[3:0]}`, with group 0-4 and:

| `word` | Data |
| --- | --- |
| 3*c* | `lut[7:0]` of CLB *c* (0-3) of the group |
| 3*c* + 1 | `lut[15:8]` of CLB *c* |
| 3*c* + 2 | the four `isel` of CLB *c*; bits 2j+1..2j are for LUT input j |
| 12, 13, 14 | bits 7:0, 15:8 and 23:16 of `{ff_en3, lsel3, ff_en2, lsel2, ff_en1, lsel1, ff_en0, lsel0}` |

`lut` is the truth table: the LUT's output is `lut[in]`, where `in = {in3, in2, in1, in0}`. `ff_en`*c* = 1 puts the
register of CLB *c* on its output, 0 the LUT.

Write in this order: clear, words 12-14 of all groups, words 2, 5, 8 and 11 of all groups, then the LUTs. In another
order, loops that the finished configuration does not have can close for some time and oscillate. Let unused LUT inputs
select a register (`isel` 0).

Then, with `clk` low, release `uio` and raise `rst_n`. To clear the CLB registers without changing the configuration,
pulse `rst_n` while `clk` is low, or hold `uio_in` at 0xFF, which selects nothing. Change `rst_n` only while `clk` is
low.

Example, a 4-bit counter whose top bit is on `uo_out[0]`: CLB *n* (0-3) is registered and toggles when CLBs 0..*n*-1
are all 1. Its inputs 0..*n* are the registers of CLBs *n*..0 (all `isel` 0). The test bench (`test/test.py`) builds this
and other circuits, and its `Config` class turns a configuration into writes.

## Speed

From static timing analysis of the layout in the slowest corner (1.08 V, 125 °C):

- from register to register through the 4 CLBs of a group: 6.8 ns
- from `ui_in` through a line and the 4 CLBs of a group to an output: 8.5 ns, plus the delay of the chip's own pins
- every further CLB in a combinational path adds up to 1.8 ns, and every further line up to 1.8 ns

So a path of up to 5 CLBs between registers always fits into the 20 ns of a 50 MHz clock, whichever way it goes. For
longer ones, add up the numbers above.

## External hardware

None. A microcontroller (such as the RP2040 on the Tiny Tapeout demo board) is needed to write the configuration.
