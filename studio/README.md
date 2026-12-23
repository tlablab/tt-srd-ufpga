# uFPGA Studio

Takes Verilog or SystemVerilog, fits it into the 57 CLBs of the uFPGA, and shows the chip running it: every CLB where
it is on the chip, with its LUT, its register and the wires in use.

![The window with a 7-segment counter](docs/window.png)

[Yosys](https://github.com/YosysHQ/yosys) does the synthesis. The placement, which on this chip is also the routing,
the bitstream and the simulation are done here, in Rust.

## Start

Needs Yosys (0.33 or later) and Rust (1.95 or later, from [rustup.rs](https://rustup.rs)).

```sh
sudo apt install yosys
cd studio
cargo run --release                 # opens with an example
cargo run --release -- my_design.sv # or with your files
```

If Yosys is not in the path, set `UFPGA_YOSYS` to it. `yowasp-yosys` from pip works too.

## The window

- **Source**: write or open a design, then press Build (Ctrl+B). Errors are marked at their line. Files that change in
  another editor are read again when you return to the window.
- **Fabric**: round lamps are LUT outputs, square ones registers. Green wires, left of a column, carry a value within
  the same clock; amber wires, right of it, carry what a register stored. Blue CLBs only pass a signal on. The pins
  are at the top edge, as on the chip: click an input to change it. Wheel to zoom, drag to move, double click to go
  back. Click a CLB to see its truth table, sources and configuration on the right.
- **Clock**: from 1 Hz to 3 MHz. At high speed the lamps show averages, so a PWM output looks dimmed. Space runs and
  pauses, the right arrow steps, R resets.
- **Waves**: click a clock, or press the left arrow, to see the whole chip as it was then. The last 100,000 clocks are
  kept. "Add wave" on a selected CLB adds its signals.
- **File > Export** writes the bitstream as hex text or as a C table: one `uio_in`, `ui_in` byte pair per
  configuration write, with the pinout in comments. `docs/info.md` in the main folder describes how to load it.

Without a window: `cargo run --release -- build my_design.sv -o my_design.hex`. See `--help`.

## What fits

The chip has 57 LUT4s with a register each, 8 inputs, 16 outputs, one clock (rising edge) and one reset. The harder
limit is the wiring. CLBs form a chain, and a LUT input reaches at most 4 CLBs back. Signals can only pass between
groups of four CLBs through a register, and they never run backwards, except into a CLB's own register or all the way
round the chain. The placer works around that in three ways:

- **Latency**: all outputs may come some clocks later than the Verilog says, which gives signals time to travel. The
  number is in the top bar. What the outputs show in the first clocks after a reset, before that many have passed, has
  no meaning.
- **Copies**: the same logic may be built in several places.
- **Jumper wires**: feedback that does not fit otherwise leaves on an output pin and returns on a free input pin. **You
  have to connect these wires outside the chip.** They are red in the window and listed in the exported files.

Settings has limits for the latency and the wires. With both at 0, the chip matches the Verilog clock for clock, but
less fits. The search is random, so two builds of the same design can differ.

What helps a design to fit:

- Leave the pins to the tool. Fixed ones often make a design impossible: each LUT input can only see two of the input
  pins, and each output pin belongs to one CLB. To fix them anyway, use the Pins tab, an attribute such as
  `(* pin = "uo_out[3]" *)` or `(* pins = "uo_out[6:0]" *)`, or Tiny Tapeout's port names.
- Mark settings that hardly ever change, such as a PWM duty, with `(* rarely_changes *)`.
- Avoid state machines in which every bit depends on every other. Counters, shift registers and pipelines fit best.

| Example | CLBs | Clocks late | Jumper wires |
| --- | --- | --- | --- |
| 4 + 4 bit adder | 10 | 0 | 0 |
| 8-bit counter with enable | about 27 | 1-2 | 0 |
| 8-bit PWM | about 24 | 5 | 0 |
| 7-segment digit, 0 to 9 | about 40 | 0 | 1 |
| PRBS-31 generator | 31 | 0 | 0 |
| 40-bit counter | 54 | 11 | 0 |

### Verilog

Everything must run from one clock; latches, derived clocks, falling edges and `inout` are refused with the line that
uses them. Registers without a reset start at a fixed value. The language is what Yosys understands. Of SystemVerilog,
packages, structs, enums, interfaces, functions and loops work. `return`, `inside` and `import` in a module header do
not (Yosys 0.33), and the error says what to write instead.

## Comparing with another fabric

`cargo run --release -- compare examples/*.sv` places each file on this chip and on a model of another fabric, which
exists only in this program. It has the same CLBs in the same groups of four, but instead of the input pins, the LUT
inputs of a group see four lines that can each carry any input pin or any of two outputs of every group. That is easy to
connect, but the selectors take space: an estimate from the cell sizes gives 10 groups (40 CLBs) in the tile, without
the extra wiring. `--groups` changes the number. The window only shows the real chip.

## Tests

```sh
cargo test --release
```

Needs Icarus Verilog. `tests/hardware.rs` builds every example and the designs in `tests/designs/`, loads each exported
bitstream into the chip's RTL (`../src`) through its pins, and compares all outputs with the original Verilog on every
clock. It does the same for the model of `compare`, written out as Verilog. `tests/window.rs` drives the window without a screen; with `UFPGA_SHOTS=folder` it also saves pictures.

## Source

| File | What |
| --- | --- |
| `src/fabric.rs` | The chip: wiring, bitstream, simulation. Also the model that `compare` uses |
| `src/synth.rs`, `src/netlist.rs` | Runs Yosys, reads the LUTs, explains errors |
| `src/place.rs` | Placement by simulated annealing, and the check of every result against the netlist |
| `src/history.rs` | Which signals need a wire back, and start values for signals that run late |
| `src/session.rs`, `src/export.rs` | A running design with its past; hex and C output |
| `src/gui/` | The window |
