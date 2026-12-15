<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

uFPGA is a micro FPGA with twelve configurable logic blocks (CLBs). Each CLB has a 4-input lookup table (LUT4)
with a programmable source on each input, followed by an optional register. The CLBs are built as three hard
macros of four, placed in a row along the bottom of the tile.

Each CLB keeps its 25 configuration bits in latches, which are about 45% smaller than flip-flops:

| Bit | Name | Meaning |
| --- | --- | --- |
| 24..17 | `isel` | Bits 2j+1..2j pick the source of LUT input j (table below) |
| 16 | `ff_en` | 1 = output is registered, 0 = output is combinational |
| 15..0 | `lut` | Truth table: output is `lut[in]`, where `in = {in3, in2, in1, in0}` |

LUT input j of CLB *n* picks one of four sources:

| `isel` | Source |
| --- | --- |
| 0 | `ui_in[(n + j) % 8]` |
| 1 | `ui_in[(n + j + 4) % 8]` |
| 2 | output of CLB *n-1-j* if it is in the same macro (combinational if that CLB is), otherwise the register of CLB *(n-1-j) mod 12* |
| 3 | register of CLB *(n - j) mod 12*: input 0 sees the CLB's own register, input 1 the previous CLB's |

The macros hold CLBs 0-3, 4-7 and 8-11. Every CLB can reach all 8 pin inputs, the outputs of the CLBs before it
in its macro (for combinational chains up to 4 CLBs long), and the registers of itself and the CLBs before it (for
state machines and shift registers, also across macros). Combinational paths stay inside a macro and only go from
lower to higher CLBs, so no configuration can make a combinational loop, and every configuration runs at 50 MHz.

`uo_out[i]` shows CLB *i*, or CLB *i+4* if bit *i* of the output select frame is set. The default (0) shows CLBs
0-7; `0xF0` shows CLBs 0-3 and 8-11.

## How to test

Hold `CFG_EN` (`uio[0]`) high for the whole configuration: the CLB registers hold their value while it is high.

The configuration is undefined at power-up. To start from a known state, write to address 15 (step 2 below,
no frame needed): this clears every configuration bit, so all LUTs output 0 and all selects are 0. `rst_n` only
clears the CLB registers, never the configuration.

Then write each frame:

1. Shift the 25-bit frame into `CFG_DATA` (`uio[1]`), MSB first, one bit per rising clock edge, with
   `CFG_WE` (`uio[3]`) low.
2. Set `CFG_ADDR` (`uio[7:4]`) and `CFG_WE` high for one clock: the frame is written. Addresses 0-11 are the
   CLBs; address 12 is the output select (frame bits 7..0); 13 and 14 do nothing; 15 clears the configuration.
3. Give one more clock with `CFG_WE` low. Data shifted on this clock is ignored, so the latches have closed before
   the frame register changes.

Then drop `CFG_EN`, pulse `rst_n` low to clear the CLB registers, and drive `ui_in` while watching `uo_out`.

`CFG_OUT` (`uio[2]`) shows the last bit of the frame register, so you can check the shift path: a frame shifted
in comes back out on `CFG_OUT`, MSB first, as the next one is shifted in.

Example, a 4-bit counter on `uo_out[3:0]`: CLB *n* (0-3) is registered and toggles when CLBs 0..*n*-1 are all 1.
Its input 0 is its own register (`isel` 3) and inputs 1..*n* are the registers of CLBs *n*-1..0 (also `isel` 3).
CLB0 is `ff_en=1, isel=0x03, lut=0x5555` (output = not in0); CLB1 is `ff_en=1, isel=0x0F, lut=0x6666`
(in0 xor in1). The test bench (`test/test.py`) builds this and other circuits.

## External hardware

None. A microcontroller (such as the RP2040 on the Tiny Tapeout demo board) is needed to write the configuration.
