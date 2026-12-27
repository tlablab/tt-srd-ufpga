# uFPGA Studio

Takes Verilog or SystemVerilog, fits it into the 20 CLBs of the uFPGA, and shows the chip running it: every CLB with
its LUT, its register and the wires in use.

![The window with a 7-segment counter](docs/window.png)

[Yosys](https://github.com/YosysHQ/yosys) does the synthesis. The placement and routing,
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
- **Fabric**: round lamps are LUT outputs, square ones registers. Wires on the right go directly from a register to the
  CLBs after it. On the left are the wires inside a group, and further out the lines that bring signals into a group:
  green ones carry a value within the same clock, amber ones what a register stored. Blue CLBs only pass a signal on.
  The pins are at the top edge: click an input to change it. Wheel to zoom, drag to move, double click to go
  back. Click a CLB to see its truth table, sources and configuration on the right.
- **Clock**: from 1 Hz to 3 MHz. At high speed the lamps show averages, so a PWM output looks dimmed. Space runs and
  pauses, the right arrow steps, R resets.
- **Waves**: click a clock, or press the left arrow, to see the whole chip as it was then. The last 100,000 clocks are
  kept. "Add wave" on a selected CLB adds its signals.
- **File > Export** writes the bitstream as hex text or as a C table: one `uio_in`, `ui_in` byte pair per
  configuration write, with the pinout in comments. `docs/info.md` in the main folder describes how to load it.

Without a window: `cargo run --release -- build my_design.sv -o my_design.hex`. See `--help`.

## What fits

The chip has 20 LUT4s with a register each, 8 inputs, 16 outputs, one clock (rising edge) and one reset. The CLBs are in
groups of four. Inside a group, a CLB sees the outputs of the ones before it, and registers up to four CLBs back, also
in the group before. Everything else comes in on the group's four lines: each carries any input pin, or the output of the
second or fourth CLB of any group. So the size of the design is mostly the limit, and then the number of different
signals that four CLBs need from elsewhere. The placer works around that in two ways:

- **Latency**: all outputs may come some clocks later than the Verilog says, which gives signals time to travel through
  registers. The number is in the top bar. What the outputs show in the first clocks after a reset, before that many
  have passed, has no meaning.
- **Copies**: the same logic may be built in several places.

Settings has a limit for the latency. With 0, the chip matches the Verilog clock for clock. The search is random, so two
builds of the same design can differ.

What helps a design to fit:

- Leave the output pins to the tool: each belongs to one CLB. Input pins are all alike. To fix pins, use the Pins tab, an
  attribute such as `(* pin = "uo_out[3]" *)` or `(* pins = "uo_out[6:0]" *)`, or Tiny Tapeout's port names.
- Mark settings that hardly ever change, such as a PWM duty, with `(* rarely_changes *)`.

| Example | CLBs |
| --- | --- |
| 4 + 4 bit adder | 7 |
| 8-bit counter with enable | 10 |
| UART transmitter with a fixed text | 10 |
| Traffic light | 12 |
| 7-segment digit, 0 to 9 | 15 |
| PRBS-15 generator | 15 |
| 8-bit PWM | 17 |
| 15-bit counter | 19 |

None of them needs extra clocks.

### Verilog

Everything must run from one clock; latches, derived clocks, falling edges and `inout` are refused with the line that
uses them. Registers without a reset start at a fixed value. The language is what Yosys understands. Of SystemVerilog,
packages, structs, enums, interfaces, functions and loops work. `return`, `inside` and `import` in a module header do
not (Yosys 0.33), and the error says what to write instead.

## Tests

```sh
cargo test --release
```

Needs Icarus Verilog. `tests/hardware.rs` builds every example and the designs in `tests/designs/`, loads each exported
bitstream into the chip's RTL (`../src`) through its pins, and compares all outputs with the original Verilog on every
clock. `tests/window.rs` drives the window without a screen; with `UFPGA_SHOTS=folder` it also saves pictures.

## Source

| File | What |
| --- | --- |
| `src/fabric.rs` | The chip: wiring, bitstream, simulation |
| `src/synth.rs`, `src/netlist.rs` | Runs Yosys, reads the LUTs, explains errors |
| `src/place.rs` | Placement by simulated annealing, and the check of every result against the netlist |
| `src/history.rs` | Start values for signals that run late |
| `src/session.rs`, `src/export.rs` | A running design with its past; hex and C output |
| `src/gui/` | The window |
