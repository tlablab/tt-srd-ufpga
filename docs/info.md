<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

uFPGA is a micro FPGA with 57 configurable logic blocks (CLBs) in one tile. Each CLB has a 4-input lookup table
(LUT4) with a programmable source on each input, followed by an optional register. Every CLB is its own hard macro
(65.28 x 7.56 um), and the macros sit in a 3 x 19 grid that covers all of the tile except for one row of cells.

Each CLB keeps 25 configuration bits:

| Name | Bits | Meaning |
| --- | --- | --- |
| `isel` | 8 | Bits 2j+1..2j pick the source of LUT input j (table below) |
| `ff_en` | 1 | 1 = output is registered, 0 = output is combinational |
| `lut` | 16 | Truth table: output is `lut[in]`, where `in = {in3, in2, in1, in0}` |

The CLBs form a chain, *n* = 0 to 56, in groups of four (0-3, 4-7, ...; CLB 56 is alone). LUT input j of CLB *n*
picks one of four sources:

| `isel` | Source |
| --- | --- |
| 0 | `ui_in[2j]` |
| 1 | `ui_in[2j+1]` |
| 2 | output of CLB *n-1-j* if it is in the same group (combinational if that CLB is), otherwise the register of CLB *(n-1-j) mod 57* |
| 3 | register of CLB *(n - j) mod 57*: input 0 sees the CLB's own register, input 1 the previous CLB's |

Combinational paths stay inside a group and only go from lower to higher CLBs, so no configuration can make a
combinational loop, and the longest path is 4 CLBs.

The last CLB of each group drives an output pin, and it can select the outputs of the other three:

| Pin | Shows |
| --- | --- |
| `uo_out[g]`, g = 0-7 | output of CLB *4g+3* |
| `uio_out[g-8]`, g = 8-13 | output of CLB *4g+3* |
| `uio_out[6]` | output of CLB 56 |
| `uio_out[7]` | register of CLB 56 |

## How to test

`rst_n` selects the mode. While it is high the fabric runs and all `uio` pins are outputs. While it is low the CLB
registers are held at 0, `uio` is the configuration address (an input), `ui_in` is the data, and every high phase of
`clk` writes the addressed 8-bit word. So stop driving `uio` before raising `rst_n`.

The configuration is undefined at power-up and there is no clear: write all 57 CLBs, three words each. For each word:

1. With `clk` low, set the address on `uio_in` and the data on `ui_in`.
2. Raise `clk`, then lower it. Keep the address and data stable until at least 5 ns after `clk` is low again.

CLB *n* is in column *n / 19* (0-2) and row *n % 19* (0-18) of the grid. Its address on `uio_in` is:

| Row | `uio_in[7:6]` | `uio_in[5:4]` | `uio_in[3:2]` | `uio_in[1:0]` |
| --- | --- | --- | --- | --- |
| 0-15 | row, bits 3:2 | row, bits 1:0 | `word` | column |
| 16-18 | column | row - 16 | `word` | 3 |

| `word` | Data |
| --- | --- |
| 0 | `{lut[11:8], lut[3:0]}` |
| 1 | `{lut[15:12], lut[7:4]}`, and sets `ff_en` = 0 |
| 3 | `{lut[15:12], lut[7:4]}`, and sets `ff_en` = 1 |
| 2 | the source selects with the two bits of each one swapped: bit 2j = `isel[2j+1]`, bit 2j+1 = `isel[2j]` |

Then, with `clk` low, release `uio` and raise `rst_n`. To clear the CLB registers without changing the configuration,
pulse `rst_n` while `clk` is low, or hold `uio_in` at 0xFF, which selects nothing. Change `rst_n` only while `clk` is
low.

Example, a 4-bit counter whose top bit is on `uo_out[0]`: CLB *n* (0-3) is registered and toggles when CLBs 0..*n*-1
are all 1. Its input 0 is its own register (`isel` 3) and inputs 1..*n* are the registers of CLBs *n*-1..0 (also
`isel` 3). The test bench (`test/test.py`) builds this and other circuits, and its `address` and `words` functions
turn a configuration into writes.

## Speed

From static timing analysis in the slowest corner (1.08 V, 125 °C); the custom cells have not been measured in silicon:

- from register to register through a chain of 4 CLBs: 13.7 ns, so any configuration runs at 50 MHz
- from `ui_in` through a chain of 4 CLBs to an output: 15.4 ns, plus the delay of the chip's own pins

## External hardware

None. A microcontroller (such as the RP2040 on the Tiny Tapeout demo board) is needed to write the configuration.
