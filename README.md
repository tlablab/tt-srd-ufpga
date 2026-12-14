![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg) ![](../../workflows/fpga/badge.svg)

# Tiny FPGA — Tiny Tapeout SystemVerilog project

A small FPGA fabric that fits in a single Tiny Tapeout tile.

- [Read the documentation for project](docs/info.md)

## Layout

| Path | What |
| --- | --- |
| `src/project.sv` | Top module `tt_um_tlablab_fpga`: pin mapping, config chain, fabric |
| `src/fpga_clb.sv` | One configurable logic block (LUT4 + optional register) |
| `test/` | cocotb testbench (`tb.sv`, `test.py`) |
| `info.yaml` | Tiny Tapeout metadata: top module, source list, pinout |

When adding a source file, list it in both `info.yaml` (`source_files`) and `test/Makefile` (`PROJECT_SOURCES`).

## Running the tests

Needs Icarus Verilog (12+) and Python.

```sh
python3 -m venv venv && . venv/bin/activate
pip install -r test/requirements.txt
cd test && make
```

Waveforms are written to `test/tb.fst` (open with GTKWave or Surfer).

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
