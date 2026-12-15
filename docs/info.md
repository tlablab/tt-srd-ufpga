<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

uFPGA is a micro FPGA: eight configurable logic blocks (CLBs), each a 4-input lookup table (LUT4) followed by an
optional register. All configuration bits sit on one serial shift chain.

Each CLB has 17 configuration bits:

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

1. Hold `CFG_EN` (`uio[0]`) high and shift the 136-bit bitstream into `CFG_DATA` (`uio[1]`), MSB first,
   one bit per rising clock edge. The bitstream is `{CLB7, CLB6, ..., CLB0}`, 17 bits per CLB.
   The registers in the CLBs hold their value while `CFG_EN` is high.
2. Drop `CFG_EN` and pulse `rst_n` low to clear the CLB registers.
3. Drive `ui_in` and watch `uo_out`.

The old configuration appears on `CFG_OUT` (`uio[2]`) while a new one is shifted in, so you can read it back.

Example: to make an 8-bit shift register on `uo_out` fed from `ui_in[0]`, set CLB0 to
`ff_en=1, lut=0xAAAA` (output = `in0`) and CLB1..7 to `ff_en=1, lut=0xFF00` (output = `in3`).

## External hardware

None. A microcontroller (such as the RP2040 on the Tiny Tapeout demo board) is needed to shift in the bitstream.
