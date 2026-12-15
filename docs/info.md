<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

uFPGA is a micro FPGA: eight configurable logic blocks (CLBs), each a 4-input lookup table (LUT4) followed by an
optional register. Each CLB is a hard macro, and the eight are placed in a 4x2 grid on the tile.

Each CLB keeps its 17 configuration bits in latches, which take about 37% less area than flip-flops. A CLB is
configured by writing one 17-bit frame to it:

| Bit | Name | Meaning |
| --- | --- | --- |
| 16 | `ff_en` | 1 = output is registered, 0 = output is combinational |
| 15..0 | `lut` | Truth table: output is `lut[in]`, where `in = {in3, in2, in1, in0}` |

The inputs of CLB *i* are wired as:

| LUT input | Source |
| --- | --- |
| `in0` | `ui_in[i]` |
| `in1` | `ui_in[(i+1) % 8]` |
| `in2` | `ui_in[(i+2) % 8]` |
| `in3` | registered output of CLB *(i-1) % 8* |

CLB *i* drives `uo_out[i]`.

## How to test

Hold `CFG_EN` (`uio[0]`) high for the whole configuration. The CLB registers hold their value while it is high.
Then, for each CLB:

1. Shift its 17-bit frame into `CFG_DATA` (`uio[1]`), MSB (`ff_en`) first, one bit per rising clock edge, with
   `CFG_WE` (`uio[3]`) low.
2. Set `CFG_ADDR` (`uio[6:4]`) to the CLB number and `CFG_WE` high for one clock: the frame is written.
3. Give one more clock with `CFG_WE` low. Data shifted on this clock is ignored, so the latches have closed before
   the frame register changes.

Then drop `CFG_EN`, pulse `rst_n` low to clear the CLB registers, and drive `ui_in` while watching `uo_out`.

`CFG_OUT` (`uio[2]`) shows the last bit of the frame register, so you can check the shift path: a frame shifted
in comes back out on `CFG_OUT`, MSB first, as the next one is shifted in.

Example: to make an 8-bit shift register on `uo_out` fed from `ui_in[0]`, write CLB0 with `ff_en=1, lut=0xAAAA`
(output = `in0`) and CLB1..7 with `ff_en=1, lut=0xFF00` (output = `in3`).

## External hardware

None. A microcontroller (such as the RP2040 on the Tiny Tapeout demo board) is needed to write the configuration.
