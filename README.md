![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg) ![](../../workflows/fpga/badge.svg)

# uFPGA — a micro FPGA for Tiny Tapeout

A small FPGA fabric that fits in a single Tiny Tapeout tile: 57 LUT4 logic blocks (CLBs) with programmable inputs.
Every CLB is a hard macro of its own, and a 3 x 19 grid of them fills the tile. The CLBs are built from four custom
cells that merge the configuration bits with the multiplexers they drive. The custom cells pass DRC, LVS and SPICE
simulation, but have not been tested in silicon.

- [Read the documentation for project](docs/info.md)
- [uFPGA Studio](studio/README.md): synthesis from Verilog, placement and a live view of the running chip

## Layout

| Path | What |
| --- | --- |
| `src/project.sv` | Top module `tt_um_tlablab_ufpga`: the CLB array, config address decoder, buffers |
| `src/tlablab_ufpga_array.sv` | The 57 CLBs and the connections between them; hardened as a macro |
| `src/tlablab_ufpga_clb.sv` | One CLB: input multiplexers, LUT4, optional register, 25 config bits; hardened as a macro |
| `src/config.json` | Tile build config, with the position of the array and of every cell (written by `macros/array/place_glue.py`) |
| `src/pdn_cfg.tcl` | Tile power grid |
| `macros/cells/` | Custom cells: views (GDS, LEF, timing, SPICE, Verilog models) and the scripts that generate and check them (`src/`) |
| `macros/clb/` | CLB macro: placement and build config (`gen_floorplan.py`), LEF abstract (`gen_lef.py`), `harden.sh`, and the built views |
| `macros/array/` | Array macro: wiring and build config (`gen_array.py`), LEF abstract (`gen_lef.py`), `harden.sh`, the built views, and the placement of the tile's cells (`place_glue.py`) |
| `studio/` | uFPGA Studio, the design tool for the chip (Rust) |
| `test/` | cocotb testbench (`tb.sv`, `test.py`, with a Python model of the fabric) |
| `info.yaml` | Tiny Tapeout metadata: top module, source list, pinout |

Only `src/project.sv` is in `info.yaml`'s `source_files`: the tile build uses the hardened macro from
`macros/array/` for the rest. RTL simulation uses all the sources (`PROJECT_SOURCES` in `test/Makefile`).

## How it fits

- Rows 0-37 of the tile hold 19 rows of CLBs, two cell rows each, in 3 columns. CLBs abut on all sides.
- Row 38, next to the pins, holds the address decoder and the buffers: 70 standard cells.
- There are three levels: CLB, array of 57 CLBs, tile. The router could not finish the wiring between the CLBs, which
  have hardly any space between them, so `macros/array/gen_array.py` draws it on tracks that every CLB keeps free. The
  router only does the inside of a CLB, and row 38.
- Each column has one VGND and one VPWR stripe on Metal4. The stripes belong to the tile's power grid.
- Nothing is placed or resized automatically: the positions are the result of two annealing runs, one for the cells in
  a CLB (`macros/clb/gen_floorplan.py` has the result) and one for row 38 (`macros/array/place_glue.py`).

## Changing the fabric

The tile build does not rebuild the macros. After changing a custom cell, `src/tlablab_ufpga_clb.sv` or
`macros/clb/gen_floorplan.py`, rebuild the CLB, then the array, and commit the new views:

```sh
pip install librelane==3.1.0rc1   # the version the GDS action uses for ihp-sg13cmos5l; needs Docker
./macros/clb/harden.sh
./macros/array/harden.sh
```

After changing `src/tlablab_ufpga_array.sv` or `macros/array/gen_array.py`, only the second one is needed.

After changing the cells of row 38 in `src/project.sv`, build the tile once for its netlist (it may fail after
synthesis), run `python3 macros/array/place_glue.py` (needs g++), then `macros/array/harden.sh`: the placement also
chooses where the array's pins are.

After a tile build, also run `python3 macros/array/check_stripes.py runs/wokwi/final/def/tt_um_tlablab_ufpga.def`. A pin
of the array too close to a power stripe makes the flow leave out parts of the power grid, and none of its own checks
notice.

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
