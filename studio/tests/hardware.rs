//! From Verilog to the real chip: every design is built, its exported bitstream is loaded into the chip's RTL
//! (`../src`) through the pins, and all outputs are compared with the original Verilog, clock by clock, in Icarus Verilog.
//! The simulator behind the window must agree with the RTL as well.
//!
//! There is no RTL of the fabric that `compare` studies, so what it is configured to do is written out as Verilog.

use std::path::{Path, PathBuf};
use std::process::Command;
use ufpga_studio::export::{hex, parse_hex};
use ufpga_studio::fabric::{Fabric, K, N_PIN, Sim, Source as Wire};
use ufpga_studio::place::{Options, Placement, Progress, place_on};
use ufpga_studio::session::{Port, Session};
use ufpga_studio::synth::{Settings, Source, Synthesis, synthesize};

const ROUNDS: usize = 6;
const CLOCKS: usize = 3000;

fn run(command: &mut Command) -> String {
    let out = command.output().unwrap_or_else(|e| panic!("this test needs Icarus Verilog: {command:?}: {e}"));
    let text = String::from_utf8_lossy(&out.stdout).into_owned() + &String::from_utf8_lossy(&out.stderr);
    assert!(out.status.success(), "{command:?} failed:\n{text}");
    text
}

fn testbench(s: &Synthesis, p: &Placement, ports: &[Port], hex_file: &Path) -> String {
    let settle = p.latency + p.net.max_age() + 30;
    let mut tb = String::from("`timescale 1ns/1ps\nmodule tb;\n  reg clk = 0, rst_n = 0;\n  reg [7:0] data = 0, addr = 8'hFF;\n");
    tb += "  wire [7:0] ui_run, uo, uio, oe;\n  wire [15:0] pins = {uio, uo};\n";
    tb += "  tt_um_tlablab_ufpga chip (.ui_in(rst_n ? ui_run : data), .uo_out(uo), .uio_in(addr), .uio_out(uio),\n";
    tb += "                            .uio_oe(oe), .ena(1'b1), .clk(clk), .rst_n(rst_n));\n";
    let mut wires = vec!["1'b0".to_string(); 8];
    let mut connect = vec![];
    if let Some(c) = &s.clock {
        connect.push(format!(".{c}(clk)"));
    }
    if let Some(r) = &s.reset {
        connect.push(format!(".{r}({}rst_n)", if r.contains('n') { "" } else { "!" }));
    }
    let (mut random, mut hold) = (String::new(), String::new());
    let (mut check, mut push) = (String::new(), String::new());
    for q in ports {
        let (name, w) = (&q.name, q.pins.len());
        connect.push(format!(".{name}(p_{name})"));
        if q.is_input {
            tb += &format!("  reg [{}:0] p_{name} = 0;\n", w - 1);
            q.pins
                .iter()
                .enumerate()
                .filter_map(|(b, p)| Some((b, (*p)?)))
                .for_each(|(b, p)| wires[p] = format!("p_{name}[{b}]"));
            let is_static = p.net.inputs.iter().any(|i| i.is_static && i.name.split('[').next() == Some(name));
            if is_static {
                hold += &format!("      p_{name} = $random;\n");
            } else {
                // Rounds differ in how often inputs change
                random += &format!("        if ($urandom % (1 << (round % 3)) == 0) p_{name} = $random;\n");
            }
        } else {
            tb += &format!("  wire [{}:0] p_{name};\n  reg [{}:0] late_{name} [0:{}];\n", w - 1, w - 1, p.latency);
            push += &format!("        late_{name}[t % {}] = p_{name};\n", p.latency + 1);
            for (b, pin) in q.pins.iter().enumerate() {
                let Some(pin) = pin else { continue };
                check += &format!(
                    "          want = late_{name}[(t + 1) % {}]; if (want[{b}] !== 1'bx) begin compared = compared + 1; ",
                    p.latency + 1
                );
                check += &format!(
                    "if (pins[{pin}] !== want[{b}]) begin errors = errors + 1; if (errors < 10) $display(\"WRONG {name}[{b}] round %0d clock %0d\", round, t); end end\n"
                );
            }
        }
    }
    p.jumpers.iter().for_each(|j| wires[j.ui] = format!("pins[{}]", j.pin));
    wires.reverse();
    tb += &format!("  assign ui_run = {{{}}};\n  {} dut ({});\n", wires.join(", "), s.top, connect.join(", "));
    tb += "  integer file, got, round, t, errors = 0, compared = 0, a, d;\n  reg [31:0] want;\n  reg [8*200:1] line;\n";
    tb += &format!("  initial begin\n    file = $fopen(\"{}\", \"r\");\n    while (!$feof(file)) begin\n", hex_file.display());
    tb += "      line = 0; got = $fgets(line, file);\n      if ($sscanf(line, \"%h %h\", a, d) == 2) begin\n";
    tb += "        #5 addr = a; data = d; #5 clk = 1; #5 clk = 0;\n      end\n    end\n";
    tb +=
        &format!("    for (round = 0; round < {ROUNDS}; round = round + 1) begin\n      #5 addr = 8'hFF; #5 rst_n = 0;\n{hold}");
    tb += "      repeat (4) begin #5 clk = 1; #5 clk = 0; end\n      #5 rst_n = 1;\n";
    tb += &format!(
        "      for (t = 0; t < {CLOCKS}; t = t + 1) begin\n{random}        #4;\n{push}        if (t >= {settle}) begin\n{check}        end\n"
    );
    tb += "        if (round == 0 && t < 400) $display(\"PINS %h %h\", ui_run, pins);\n";
    tb += "        #1 clk = 1; #5 clk = 0;\n      end\n    end\n";
    tb + "    $display(\"DONE %0d compared, %0d wrong\", compared, errors);\n    $finish;\n  end\nendmodule\n"
}

/// The configured fabric, in place of the chip.
fn as_verilog(p: &Placement) -> String {
    let n = p.fabric.clbs;
    let mut v = String::from("module tt_um_tlablab_ufpga (input [7:0] ui_in, uio_in, output [7:0] uo_out, uio_out, uio_oe,\n");
    v += &format!(
        "  input ena, clk, rst_n);\n  wire [{0}:0] lut, out;\n  reg [{0}:0] q;\n  assign uio_oe = {{8{{rst_n}}}};\n",
        n - 1
    );
    v += "  always @(posedge clk or negedge rst_n) if (!rst_n) q <= 0; else q <= lut;\n";
    for (i, c) in p.bits.0[..n].iter().enumerate() {
        let wire = |j: usize| match p.source(i, j) {
            Wire::Ui(k) => format!("ui_in[{k}]"),
            Wire::Out(m) => format!("out[{m}]"),
            Wire::Q(m) => format!("q[{m}]"),
        };
        let inputs = (0..K).rev().map(wire).collect::<Vec<_>>().join(", ");
        v += &format!("  wire [15:0] table{i} = 16'h{:04X};\n  assign lut[{i}] = table{i}[{{{inputs}}}];\n", c.lut);
        v += &format!("  assign out[{i}] = {}[{i}];\n", if c.ff { "q" } else { "lut" });
    }
    let pin = |p: usize| if p < 8 { format!("uo_out[{p}]") } else { format!("uio_out[{}]", p - 8) };
    for (i, (m, register)) in p.fabric.pins.iter().enumerate() {
        v += &format!("  assign {} = {}[{m}];\n", pin(i), if *register { "q" } else { "out" });
    }
    v + "endmodule\n"
}

fn check(file: &str, fabric: Fabric) {
    let root = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    let path = root.join(file);
    let source = Source::read(&path).unwrap();
    let s = synthesize(&[source], &Settings::default()).unwrap_or_else(|(m, log)| panic!("{file}: {m:?}\n{log}"));
    // Most need a second; do not spend long on looking for better placements
    let quick = Options { seconds: 8.0, ..Options::default() };
    let p = place_on(&fabric, &s.netlists, &quick, &Progress::default())
        .or_else(|_| place_on(&fabric, &s.netlists, &Options::default(), &Progress::default()));
    let p = p.unwrap_or_else(|e| panic!("{file}: {e}"));
    let text = hex(&p, &s.top);
    assert_eq!(parse_hex(&text).unwrap(), p.bits, "{file}: the bitstream changes when written and read back");

    let dir = std::env::temp_dir().join(format!("ufpga-hardware-{}-{}-{}", std::process::id(), s.top, fabric.clbs));
    std::fs::create_dir_all(&dir).unwrap();
    let (hex_file, tb_file, vvp) = (dir.join("design.hex"), dir.join("tb.sv"), dir.join("tb.vvp"));
    std::fs::write(&hex_file, text).unwrap();
    std::fs::write(&tb_file, testbench(&s, &p, &Session::new(p.clone()).ports, &hex_file)).unwrap();
    let rtl = [
        "src/project.sv",
        "src/tlablab_ufpga_array.sv",
        "src/tlablab_ufpga_clb.sv",
        "macros/cells/verilog/tlablab_ufpga_cells.v",
    ];
    let rtl = rtl.map(|f| root.join("..").join(f));
    let model = dir.join("fabric.v");
    std::fs::write(&model, as_verilog(&p)).unwrap();
    let chip = if fabric.outside.is_none() { rtl.to_vec() } else { vec![model] };
    run(Command::new("iverilog").args(["-g2012", "-s", "tb", "-o"]).arg(&vvp).arg(&tb_file).arg(&path).args(chip));
    let out = run(Command::new("vvp").arg("-n").arg(&vvp));

    let done = out.lines().find(|l| l.starts_with("DONE")).unwrap_or_else(|| panic!("{file}: no result:\n{out}"));
    let numbers: Vec<usize> = done.split_whitespace().filter_map(|w| w.parse().ok()).collect();
    assert!(numbers[0] > CLOCKS, "{file}: too little was compared: {done}");
    assert_eq!(numbers[1], 0, "{file}: the chip differs from the Verilog:\n{out}");

    // The same inputs through the simulator of the window
    let mut sim = if fabric.outside.is_none() { Sim::new(&p.bits, vec![]) } else { p.sim() };
    let mut lines = 0;
    for l in out.lines().filter_map(|l| l.strip_prefix("PINS ")) {
        let (ui, pins) = l.split_once(' ').unwrap();
        let ui = u8::from_str_radix(ui, 16).unwrap_or_else(|_| panic!("{file}: undefined input {l}"));
        let pins = u16::from_str_radix(pins, 16).unwrap_or_else(|_| panic!("{file}: undefined output {l}"));
        let v = sim.eval(ui);
        let wrong: Vec<usize> =
            (0..N_PIN).filter(|&i| (v.pins ^ pins) >> i & 1 == 1).map(|i| fabric.pins[i].0 as usize).collect();
        assert!(wrong.is_empty(), "{file}: the simulator differs from the RTL at clock {lines} in CLBs {wrong:?}");
        sim.clock(ui);
        lines += 1;
    }
    assert_eq!(lines, 400, "{file}");
    std::fs::remove_dir_all(&dir).unwrap();
    println!("{file}: {} CLBs, {} clocks late, {} jumpers, {done}", p.used(), p.latency, p.jumpers.len());
}

/// The model has fewer CLBs than the chip.
fn too_big(file: &str) {
    let source = Source::read(&PathBuf::from(env!("CARGO_MANIFEST_DIR")).join(file)).unwrap();
    let s = synthesize(&[source], &Settings::default()).unwrap_or_else(|(m, log)| panic!("{file}: {m:?}\n{log}"));
    let e = place_on(&Fabric::clusters(10), &s.netlists, &Options::default(), &Progress::default()).unwrap_err();
    assert!(e.contains("the chip has 40"), "{e}");
}

macro_rules! designs {
    ($($name:ident $file:literal)*) => {
        $(#[test] fn $name() { check($file, Fabric::chip()); })*
        /// The same on the fabric that is only a model.
        mod clusters {
            use super::*;
            $(#[test] fn $name() {
                if stringify!($name) == "blinker" { too_big($file) } else { check($file, Fabric::clusters(10)) }
            })*
        }
    };
}

designs! {
    adder "examples/adder.sv"
    blinker "examples/blinker.sv"
    counter "examples/counter.sv"
    digit "examples/digit.sv"
    lock "examples/lock.sv"
    pwm "examples/pwm.sv"
    random "examples/random.sv"
    running_light "examples/running_light.sv"
    traffic_light "examples/traffic_light.sv"
    uart_hello "examples/uart_hello.sv"
    accumulator "tests/designs/accumulator.v"
    delay "tests/designs/delay.sv"
    language "tests/designs/language.sv"
    rollover "tests/designs/rollover.sv"
    tt_um_fixed "tests/designs/tt_um_fixed.v"
    updown "tests/designs/updown.sv"
}
