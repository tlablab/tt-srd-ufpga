![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg) ![](../../workflows/fpga/badge.svg)

# uFPGA — a micro FPGA for Tiny Tapeout

A small FPGA fabric that fits in a single Tiny Tapeout tile: 20 LUT4 logic blocks (CLBs) in 5 groups of four, with
programmable inputs. It is made only of the PDK's standard cells. The groups are five copies of one hard macro.

- [Read the documentation for project](docs/info.md)
- [uFPGA Studio](studio/README.md): synthesis from Verilog, placement and a live view of the running chip

## Layout

| Path | What |
| --- | --- |
| `src/project.sv` | Top module `tt_um_tlablab_ufpga`: the 5 groups, config address decoder, buffers |
| `src/tlablab_ufpga_group.sv` | A group: 4 CLBs, and the 4 lines that bring in signals from outside |
| `src/tlablab_ufpga_clb.sv` | One CLB: input multiplexers, LUT4, optional register, config bits |
| `src/tlablab_ufpga_prims.sv` | Config bit, multiplexer and buffer, as standard cells and as behavioural models |
| `src/config.json` | Tile build config, with the position of the macros and of every other cell (written by `layout/place.py`) |
| `src/pdn_cfg.tcl` | Tile power grid |
| `src/ufpga.sdc` | Timing constraints, for the group and the tile |
| `macros/group/` | Group macro: build config, pins and placement (`config.json`, `pins.def`, written by `layout/place.py`), `harden.sh`, LEF abstract (`gen_lef.py`) and the built views |
| `layout/` | The placer (`place.py`), and a check of the finished wiring (`check_wires.py`) |
| `studio/` | uFPGA Studio, the design tool for the chip (Rust) |
| `test/` | cocotb testbench (`tb.sv`, `test.py`, with a Python model of the fabric) |
| `info.yaml` | Tiny Tapeout metadata: top module, source list, pinout |

Only `project.sv` and `tlablab_ufpga_prims.sv` are in `info.yaml`'s `source_files`: the tile build uses the hardened macro
from `macros/group/` for the rest. RTL simulation uses all the sources (`PROJECT_SOURCES` in `test/Makefile`).

## How it fits

A group takes 7 of the tile's 39 rows, over their whole width, and its cells fill 91 % of that. The groups are stacked, every
other one upside down, so that they share the power rails between them. The 4 rows that are left, next to the pins, hold the
address decoder and the buffers. There is no room for a sixth group.

- A config bit is a loop of two gates, `a21oi_1` and `nor2_1`: 9 sites wide, where the smallest latch of the PDK has 15.
  The price is that a write can only set the bit, so there is a clear for all of them.
- Multiplexers are `mux4_1` cells. Trees of `a22oi_1` are a little smaller, but they have twice as many pins, and the router
  runs out of Metal2.
- All cells are instantiated by hand with fixed names, except for the 8 buffers that Yosys adds at the outputs of the group.
  `layout/place.py` places them, by annealing. With OpenROAD's
  own placement at such a density, the router does not finish.
- `GRT_LAYER_ADJUSTMENTS` keeps long wires in the group off Metal2, which the router needs to reach the pins of the cells.
- What all groups share is a Metal4 line over the whole height of the macro, at the same place in all of them. The other pins
  are short Metal3 bars across several free Metal4 tracks, so that the wire of each group can take another one.
- The tile draws its power stripes on top of the ones in the macros.
- There is no clock tree: one buffer drives the 20 registers.

## Changing the fabric

The tile build does not rebuild the macro. After changing the group, the CLB or the primitives:

```sh
pip install librelane==3.1.0rc1   # the version the GDS action uses for ihp-sg13cmos5l; needs Docker
python -m librelane --dockerized --pdk ihp-sg13cmos5l --run-tag place --to OpenROAD.Floorplan macros/group/config.json
python3 layout/place.py group macros/group/runs/place   # only if cells or pins have changed; needs g++
./macros/group/harden.sh
```

This moves the pins of the macro, so the tile's own cells need a new placement too, as after a change of `src/project.sv`:

```sh
./tt/tt_tool.py --create-user-config --pdk ihp-sg13cmos5l
python -m librelane --dockerized --pdk ihp-sg13cmos5l --run-tag place --to Odb.ApplyDEFTemplate src/config_merged.json
python3 layout/place.py tile src/runs/place
./tt/tt_tool.py --create-user-config --pdk ihp-sg13cmos5l
./tt/tt_tool.py --harden --pdk ihp-sg13cmos5l
```

Then run two checks of what the flow does not notice:

```sh
python3 macros/group/check_stripes.py runs/wokwi/final/def/tt_um_tlablab_ufpga.def   # power stripes cut at the macros
python layout/check_wires.py runs/wokwi   # shorts between wires of the tile and of the macros
```

The sources have a behavioural version of every cell, used for simulation and by the studio's tests. The gate-level test
checks that the cells do the same.

## Running the tests

Needs Icarus Verilog (12+) and Python.

```sh
python3 -m venv venv && . venv/bin/activate
pip install -r test/requirements.txt
cd test && make
```

Waveforms are written to `test/tb.fst` (open with GTKWave or Surfer).

The gate-level test (`make GATES=yes`, run by the GDS action) needs Icarus Verilog 13: version 12 cannot
simulate the PDK's flip-flop models.

## What is Tiny Tapeout?

Tiny Tapeout is an educational project that aims to make it easier and cheaper than ever to get your digital and analog designs manufactured on a real chip.

To learn more and get started, visit https://tinytapeout.com.

## Enable GitHub actions to build the results page

- [Enabling GitHub Pages](https://tinytapeout.com/faq/#my-github-action-is-failing-on-the-pages-part)

## Resources

- [FAQ](https://tinytapeout.com/faq/)
- [Digital design lessons](https://tinytapeout.com/digital_design/)
- [Learn how semiconductors work](https://tinytapeout.com/siliwiz/)
- [Join the community](https://tinytapeout.com/discord)
- [Build your design locally](https://www.tinytapeout.com/guides/local-hardening/)

## What next?

- [Submit your design to the next shuttle](https://app.tinytapeout.com/).
- Edit [this README](README.md) and explain your design, how it works, and how to test it.
- Share your project on your social network of choice:
  - LinkedIn [#tinytapeout](https://www.linkedin.com/search/results/content/?keywords=%23tinytapeout) [@TinyTapeout](https://www.linkedin.com/company/100708654/)
  - Mastodon [#tinytapeout](https://chaos.social/tags/tinytapeout) [@matthewvenn](https://chaos.social/@matthewvenn)
  - X (formerly Twitter) [#tinytapeout](https://twitter.com/hashtag/tinytapeout) [@tinytapeout](https://twitter.com/tinytapeout)
  - Bluesky [@tinytapeout.com](https://bsky.app/profile/tinytapeout.com)
