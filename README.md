![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg) ![](../../workflows/fpga/badge.svg)

# uFPGA — a micro FPGA for Tiny Tapeout

A small FPGA fabric that fits in a single Tiny Tapeout tile: eight LUT4 logic blocks (CLBs), each a
hard macro, placed in a 4x2 grid. Each CLB keeps its configuration in latches.

- [Read the documentation for project](docs/info.md)

## Layout

| Path | What |
| --- | --- |
| `src/project.sv` | Top module `tt_um_tlablab_ufpga`: pins, frame register, CLB instances |
| `src/tlablab_ufpga_clb.sv` | One CLB (LUT4 + optional register, 17 config latches), hardened as a macro |
| `src/config.json` | Tile build config: macro grid placement (`MACROS`) and power settings |
| `src/pdn_cfg.tcl` | Tile power grid: connects the tile's Metal4 stripes to the CLB macros |
| `macros/clb/` | CLB macro: build config (`config.json`, `pdn_cfg.tcl`, `pin_order.cfg`), `harden.sh`, and the built views (GDS, LEF, netlists, timing) |
| `test/` | cocotb testbench (`tb.sv`, `test.py`) |
| `info.yaml` | Tiny Tapeout metadata: top module, source list, pinout |

`src/tlablab_ufpga_clb.sv` is not in `info.yaml`'s `source_files`: the tile build uses the hardened macro from
`macros/clb/` instead. RTL simulation uses the source (`PROJECT_SOURCES` in `test/Makefile`).

## Changing the CLB

The tile build does not rebuild the macro. After changing `src/tlablab_ufpga_clb.sv` (or anything in
`macros/clb/`), rebuild it and commit the new views:

```sh
pip install librelane==3.1.0rc1   # the version the GDS action uses for ihp-sg13cmos5l; needs Docker
./macros/clb/harden.sh
```

If the macro's size or pins change, check the grid positions in `src/config.json`: every macro must be crossed by
a pair of the tile's Metal4 power stripes (x = 12.88 + 50k um), and the column spacing must stay a multiple of
0.48 um so the pins line up with the routing tracks.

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
