//! Bitstreams for the outside world.

use crate::fabric::{Bitstream, N, pin_name};
use crate::place::Placement;

/// What the design's ports are connected to, one line each.
pub fn pin_report(p: &Placement) -> Vec<String> {
    let inputs = p.net.inputs.iter().zip(&p.input_pins).map(|(i, pin)| format!("{:<16} ui_in[{pin}]", i.name));
    let outputs = p.net.outputs.iter().zip(&p.output_pins).map(|(o, &pin)| format!("{:<16} {}", o.name, pin_name(pin)));
    let wires = p.jumpers.iter().map(|j| format!("{:<16} {} -> ui_in[{}]", "(jumper wire)", pin_name(j.pin), j.ui));
    inputs.chain(outputs).chain(wires).collect()
}

/// Text with one configuration write per line: `uio_in ui_in`, both in hex. `#` starts a comment.
pub fn hex(p: &Placement, name: &str) -> String {
    let mut s = format!("# {name}, for the uFPGA: {} of {N} CLBs, outputs {} clocks late\n", p.used(), p.latency);
    s += "# With rst_n = 0, for each line: put the first byte on uio_in and the second on ui_in, then pulse clk.\n";
    s += "# Then, with clk low, release uio and raise rst_n.\n";
    pin_report(p).iter().for_each(|l| s += &format!("# {l}\n"));
    p.bits.writes().iter().for_each(|(a, d)| s += &format!("{a:02X} {d:02X}\n"));
    s
}

/// Read back what `hex` wrote.
pub fn parse_hex(text: &str) -> Result<Bitstream, String> {
    let mut writes = vec![];
    for (i, line) in text.lines().enumerate() {
        let line = line.split('#').next().unwrap().trim();
        if line.is_empty() {
            continue;
        }
        let bytes: Vec<u8> = line.split_whitespace().filter_map(|w| u8::from_str_radix(w, 16).ok()).collect();
        let [addr, data] = bytes[..] else { return Err(format!("line {}: expected two hex bytes", i + 1)) };
        writes.push((addr, data));
    }
    Bitstream::from_writes(&writes)
}

/// The same writes as a C table, for a microcontroller.
pub fn c_header(p: &Placement, name: &str) -> String {
    let id: String = name.chars().map(|c| if c.is_ascii_alphanumeric() { c } else { '_' }).collect();
    let mut s = format!("// {name}, for the uFPGA: {} of {N} CLBs, outputs {} clocks late\n", p.used(), p.latency);
    s += "// With rst_n = 0, for each pair: put [0] on uio_in and [1] on ui_in, then pulse clk.\n";
    s += "// Then, with clk low, release uio and raise rst_n.\n";
    pin_report(p).iter().for_each(|l| s += &format!("//   {l}\n"));
    let writes = p.bits.writes();
    s += &format!("#include <stdint.h>\n\nstatic const uint8_t {id}_bitstream[{}][2] = {{\n", writes.len());
    for row in writes.chunks(6) {
        let row: Vec<String> = row.iter().map(|(a, d)| format!("{{0x{a:02X}, 0x{d:02X}}}")).collect();
        s += &format!("    {},\n", row.join(", "));
    }
    s + "};\n"
}
