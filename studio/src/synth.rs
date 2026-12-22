//! Verilog to LUTs, with Yosys.
//!
//! Yosys runs twice. The first pass elaborates the design, so that the clock, the reset and the ports can be found and
//! mistakes that the fabric cannot express are reported by line. The second simulates the reset to learn each
//! register's reset value, ties the reset off (the chip's own `rst_n` does that job for free) and maps to LUT4s.

use crate::fabric::{N_PIN, N_UI};
use crate::netlist::{Netlist, PortSettings};
use serde_json::Value;
use std::collections::{BTreeMap, BTreeSet};
use std::path::{Path, PathBuf};
use std::process::{Command, Stdio};
use std::time::{Duration, Instant};

/// A source file; the text may differ from the file on disk while it is being edited.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Source {
    pub path: PathBuf,
    pub text: String,
}

impl Source {
    pub fn read(path: &Path) -> Result<Self, String> {
        let text = std::fs::read_to_string(path).map_err(|e| format!("{}: {e}", path.display()))?;
        Ok(Self { path: std::path::absolute(path).unwrap_or_else(|_| path.into()), text })
    }

    pub fn name(&self) -> String {
        self.path.file_name().map(|n| n.to_string_lossy().into_owned()).unwrap_or_else(|| "design.sv".into())
    }
}

#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Settings {
    /// Top module; found automatically if empty.
    pub top: Option<String>,
    /// Pins chosen by the user, by port bit. They win over `(* pin = "..." *)` attributes in the source.
    pub pins: BTreeMap<String, usize>,
    /// Ports that the user promises to change rarely.
    pub static_ports: BTreeSet<String>,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Severity {
    Error,
    Warning,
    Info,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Message {
    pub severity: Severity,
    pub text: String,
    /// Source file name and line.
    pub at: Option<(String, usize)>,
}

impl Message {
    pub fn new(severity: Severity, text: impl Into<String>) -> Self {
        Self { severity, text: text.into(), at: None }
    }

    pub fn error(text: impl Into<String>) -> Self {
        Self::new(Severity::Error, text)
    }
}

impl std::fmt::Display for Message {
    fn fmt(&self, f: &mut std::fmt::Formatter) -> std::fmt::Result {
        let kind = match self.severity {
            Severity::Error => "error",
            Severity::Warning => "warning",
            Severity::Info => "note",
        };
        match &self.at {
            Some((file, line)) => write!(f, "{file}:{line}: {kind}: {}", self.text),
            None => write!(f, "{kind}: {}", self.text),
        }
    }
}

/// A port bit that a pin can be chosen for.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PortBit {
    pub name: String,
    pub is_input: bool,
    pub is_static: bool,
}

#[derive(Clone, Debug, Default)]
pub struct Synthesis {
    pub top: String,
    pub clock: Option<String>,
    pub reset: Option<String>,
    pub ports: Vec<PortBit>,
    /// The design mapped in a few ways, fewest LUTs first. The placer tries them all.
    pub netlists: Vec<Netlist>,
    pub messages: Vec<Message>,
    pub log: String,
}

/// The Yosys to run: `$UFPGA_YOSYS`, else the first one in the path.
pub fn find_yosys() -> Option<PathBuf> {
    if let Some(p) = std::env::var_os("UFPGA_YOSYS") {
        return Some(p.into());
    }
    let dirs: Vec<PathBuf> = std::env::split_paths(&std::env::var_os("PATH")?).collect();
    ["yosys", "yowasp-yosys"].iter().flat_map(|n| dirs.iter().map(move |d| d.join(n))).find(|p| p.is_file())
}

/// A scratch directory that goes away with the value.
struct TempDir(PathBuf);

impl TempDir {
    fn new() -> std::io::Result<Self> {
        use std::sync::atomic::{AtomicU32, Ordering};
        static COUNT: AtomicU32 = AtomicU32::new(0);
        let name = format!("ufpga-{}-{}", std::process::id(), COUNT.fetch_add(1, Ordering::Relaxed));
        let dir = std::env::temp_dir().join(name);
        std::fs::create_dir(&dir)?;
        Ok(Self(dir))
    }
}

impl Drop for TempDir {
    fn drop(&mut self) {
        let _ = std::fs::remove_dir_all(&self.0);
    }
}

/// Run a script; returns everything Yosys printed, and whether it succeeded.
fn run_yosys(dir: &Path, name: &str, script: &str) -> Result<(String, bool), Message> {
    let yosys = find_yosys().ok_or_else(|| {
        Message::error("Yosys was not found. Install it (`sudo apt install yosys`), or set UFPGA_YOSYS to its path")
    })?;
    let fail = |e: std::io::Error| Message::error(format!("cannot run {}: {e}", yosys.display()));
    std::fs::write(dir.join(format!("{name}.ys")), script).map_err(fail)?;
    let log = std::fs::File::create(dir.join(format!("{name}.log"))).map_err(fail)?;
    let mut child = Command::new(&yosys)
        .current_dir(dir)
        .args(["-s", &format!("{name}.ys")])
        .stdin(Stdio::null())
        .stderr(log.try_clone().map_err(fail)?)
        .stdout(log)
        .spawn()
        .map_err(fail)?;
    let start = Instant::now();
    let ok = loop {
        if let Some(status) = child.try_wait().map_err(fail)? {
            break status.success();
        }
        if start.elapsed() > Duration::from_secs(120) {
            let _ = child.kill();
            let _ = child.wait();
            return Err(Message::error("Yosys took longer than two minutes; the design is probably far too large"));
        }
        std::thread::sleep(Duration::from_millis(5));
    };
    let bytes = std::fs::read(dir.join(format!("{name}.log"))).map_err(fail)?;
    Ok((String::from_utf8_lossy(&bytes).into_owned(), ok))
}

/// Pull `file:line` out of a Yosys message and turn `srcN.sv` back into the user's file name.
fn locate(text: &str, sources: &[Source]) -> (String, Option<(String, usize)>) {
    let mut at = None;
    for (i, s) in sources.iter().enumerate() {
        let tag = format!("{}:", temp_name(i, s));
        if let Some(p) = text.find(&tag) {
            let digits: String = text[p + tag.len()..].chars().take_while(char::is_ascii_digit).collect();
            at = digits.parse().ok().map(|line| (s.name(), line));
            break;
        }
    }
    let mut clean = text.to_string();
    for (i, s) in sources.iter().enumerate() {
        let temp = temp_name(i, s);
        if let Some((_, line)) = &at {
            clean = clean.replace(&format!("{temp}:{line}: "), "");
        }
        clean = clean.replace(&temp, &s.name());
    }
    (readable_tokens(clean.trim().replace("\\", "")), at)
}

/// Yosys names the tokens of its grammar: turn `TOK_ENDMODULE` into `endmodule`.
fn readable_tokens(mut text: String) -> String {
    while let Some(p) = text.find("TOK_") {
        let end = text[p..].find(|c: char| !c.is_ascii_uppercase() && c != '_').map_or(text.len(), |e| p + e);
        let word = match &text[p + 4..end] {
            "ID" => "name".into(),
            "CONSTVAL" => "number".into(),
            t => format!("`{}`", t.to_lowercase()),
        };
        text.replace_range(p..end, &word);
    }
    text
}

/// What is probably wrong with a line that Yosys cannot parse.
fn syntax_hint(line: &str) -> &'static str {
    let line = line.split("//").next().unwrap_or("");
    let has = |w: &str| line.split(|c: char| !c.is_alphanumeric() && c != '_').any(|x| x == w);
    match () {
        _ if has("return") => "Yosys does not know `return`: assign the result to the function's name",
        _ if has("inside") => "Yosys does not know `inside`: compare with each value",
        _ if has("import") => "Yosys does not take `import` here: write `package::name` where it is used",
        _ => "Often a `;` is missing on the line before",
    }
}

/// The first line that assigns to a signal inside an `always_comb`; Yosys does not say where those are.
fn find_assignment(signal: &str, sources: &[Source]) -> Option<(String, usize)> {
    let word = |c: char| c.is_alphanumeric() || c == '_' || c == '$';
    for s in sources {
        let mut inside = false;
        for (i, line) in s.text.lines().enumerate() {
            let line = line.split("//").next().unwrap_or("");
            inside = (inside || line.contains("always_comb")) && !line.contains("always_ff") && !line.contains("endmodule");
            let assigned = line.match_indices(signal).any(|(p, _)| {
                let rest = line[p + signal.len()..].trim_start();
                let rest = if rest.starts_with('[') { rest.split_once(']').map_or("", |r| r.1).trim_start() } else { rest };
                !line[..p].ends_with(word) && rest.starts_with('=') && !rest.starts_with("==")
            });
            if inside && assigned {
                return Some((s.name(), i + 1));
            }
        }
    }
    None
}

/// Sources are copied under plain names, so nothing in a path can upset the script.
fn temp_name(i: usize, s: &Source) -> String {
    let sv = s.path.extension().is_none_or(|e| e != "v");
    format!("src{i}.{}", if sv { "sv" } else { "v" })
}

fn yosys_messages(log: &str, sources: &[Source]) -> Vec<Message> {
    let mut all: Vec<Message> = vec![];
    for line in log.lines() {
        for (key, severity) in [("ERROR: ", Severity::Error), ("Warning: ", Severity::Warning)] {
            if let Some(p) = line.find(key)
                && !line.contains("Resizing cell port")
            {
                let (mut text, at) = locate(&format!("{}{}", &line[..p], &line[p + key.len()..]), sources);
                if text.starts_with("syntax error")
                    && let Some((file, n)) = &at
                {
                    let source = sources.iter().find(|s| s.name() == *file);
                    text = format!(
                        "{text}. {}",
                        syntax_hint(source.and_then(|s| s.text.lines().nth(n.saturating_sub(1))).unwrap_or(""))
                    );
                }
                let m = Message { severity, text, at };
                if !all.contains(&m) {
                    all.push(m);
                }
            }
        }
    }
    all
}

/// `true` for names such as `rst_n`, `resetn`, `i_rst` and `ares_n`.
fn is_reset_name(name: &str) -> bool {
    let n = name.to_lowercase();
    n.split('_').any(|p| {
        matches!(p, "rst" | "reset" | "rstn" | "resetn" | "nrst" | "nreset" | "arst" | "arstn" | "areset" | "aresetn" | "por")
    })
}

fn is_clock_name(name: &str) -> bool {
    name.to_lowercase().split('_').any(|p| matches!(p, "clk" | "clock"))
}

/// Pins in an attribute such as `ui_in[3]`, `uo_out[7:0]` or `uo_out[1] uio_out[4]`, most significant first.
pub fn parse_pins(text: &str, is_input: bool) -> Result<Vec<usize>, String> {
    let mut pins = vec![];
    for word in text.split([' ', ',']).filter(|w| !w.is_empty()) {
        let bad = || format!("`{word}` is not {} pin", if is_input { "an input" } else { "an output" });
        let (bank, range) = word.strip_suffix(']').and_then(|w| w.split_once('[')).ok_or_else(bad)?;
        let base = match (bank, is_input) {
            ("ui_in" | "ui", true) | ("uo_out" | "uo", false) => 0,
            ("uio_out" | "uio", false) => 8,
            _ => return Err(bad()),
        };
        let (hi, lo) = range.split_once(':').unwrap_or((range, range));
        let (hi, lo): (usize, usize) = (hi.parse().map_err(|_| bad())?, lo.parse().map_err(|_| bad())?);
        if hi.max(lo) > 7 {
            return Err(bad());
        }
        if hi >= lo { pins.extend((lo..=hi).rev().map(|i| base + i)) } else { pins.extend((hi..=lo).map(|i| base + i)) }
    }
    Ok(pins)
}

/// An attribute's text; Yosys writes numbers as 32 binary digits.
fn attribute(v: &Value) -> Option<String> {
    let s = v.as_str()?;
    if s.len() == 32 && s.bytes().all(|b| b == b'0' || b == b'1') {
        return usize::from_str_radix(s, 2).ok().map(|n| n.to_string());
    }
    Some(s.trim().into())
}

/// A module's clock, reset and ports, from the elaborated design.
struct Probe {
    top: String,
    clock: Option<String>,
    /// Port and whether it is active low.
    reset: Option<(String, bool)>,
    /// (name, direction, width) in source order.
    ports: Vec<(String, String, usize)>,
    settings: PortSettings,
    messages: Vec<Message>,
}

fn at_source(cell: &Value, sources: &[Source]) -> Option<(String, usize)> {
    let src = cell["attributes"]["src"].as_str()?;
    locate(src.split('|').next()?, sources).1
}

fn probe(json: &Value, sources: &[Source], user: &Settings) -> Result<Probe, Vec<Message>> {
    let modules = json["modules"].as_object().ok_or_else(|| vec![Message::error("Yosys wrote no modules")])?;
    let (top, m) = modules
        .iter()
        .find(|(_, m)| m["attributes"]["top"].is_string())
        .or_else(|| modules.iter().next())
        .ok_or_else(|| vec![Message::error("no module found")])?;
    let (mut errors, mut messages) = (vec![], vec![]);
    let mut settings = PortSettings::default();
    let mut ports = vec![];
    let mut port_of_bit = BTreeMap::new();
    for (name, p) in m["ports"].as_object().into_iter().flatten() {
        let dir = p["direction"].as_str().unwrap_or("").to_string();
        let bits = p["bits"].as_array().map(Vec::len).unwrap_or(0);
        if dir == "inout" {
            errors.push(Message::error(format!("port {name} is inout; split it into an input and an output")));
        }
        for b in p["bits"].as_array().into_iter().flatten().filter_map(Value::as_u64) {
            port_of_bit.entry(b).or_insert(name.clone());
        }
        ports.push((name.clone(), dir, bits));
    }

    // Clock and reset, from what the registers use
    let mut clocks = BTreeMap::new();
    let mut resets = BTreeSet::new();
    let mut uses = BTreeSet::new();
    for (name, c) in m["cells"].as_object().into_iter().flatten() {
        let kind = c["type"].as_str().unwrap_or("");
        let at = at_source(c, sources);
        let mut fail = |text: String| errors.push(Message { severity: Severity::Error, text, at: at.clone() });
        for (port, bits) in c["connections"].as_object().into_iter().flatten() {
            for b in bits.as_array().into_iter().flatten().filter_map(Value::as_u64) {
                uses.insert((port.as_str(), b));
            }
        }
        if kind.contains("latch") || kind == "$sr" {
            fail("this is a latch; the fabric only has registers. Give the signal a value in every branch".into());
        } else if kind.starts_with("$mem") {
            continue;
        } else if kind.contains("dff") {
            if kind == "$aldff" || kind == "$aldffe" || kind.starts_with("$dffsr") {
                fail("a register with an asynchronous load or set/reset pair does not fit the fabric".into());
                continue;
            }
            if c["parameters"]["CLK_POLARITY"].as_str().is_some_and(|p| p.ends_with('0')) {
                fail("this register uses the falling clock edge; the fabric only has the rising one".into());
            }
            match c["connections"]["CLK"][0].as_u64().and_then(|b| port_of_bit.get(&b)) {
                Some(p) => {
                    // The first line of each clock
                    let line = clocks.entry(p.clone()).or_insert(at.clone());
                    if at.is_some() && (line.is_none() || *line > at) {
                        *line = at.clone();
                    }
                }
                None => fail(
                    "this register is clocked by logic, as in a ripple counter. All registers share the clock pin: \
                              use the one clock, and an `if` to act on some edges only"
                        .into(),
                ),
            }
            if let Some(arst) = c["connections"]["ARST"][0].as_u64() {
                let low = c["parameters"]["ARST_POLARITY"].as_str().is_some_and(|p| p.ends_with('0'));
                match port_of_bit.get(&arst) {
                    Some(p) => drop(resets.insert((p.clone(), low))),
                    None => fail("an asynchronous reset made by logic does not fit the fabric; use a synchronous one".into()),
                }
            }
        } else if !kind.starts_with('$') {
            fail(format!("module {kind} ({name}) is not defined"));
        }
    }
    let inputs = || ports.iter().filter(|p| p.1 == "input");
    if clocks.len() > 1 {
        let list: Vec<_> = clocks.keys().cloned().collect();
        let text = format!("the fabric has one clock, but the design uses {}", list.join(" and "));
        errors.push(Message { severity: Severity::Error, text, at: clocks.values().max().cloned().flatten() });
    }
    let clock = clocks.into_keys().next().or_else(|| inputs().find(|p| is_clock_name(&p.0)).map(|p| p.0.clone()));
    if resets.len() > 1 {
        let list: Vec<_> = resets.iter().map(|r| r.0.clone()).collect();
        errors.push(Message::error(format!("the fabric has one asynchronous reset, but the design uses {}", list.join(" and "))));
    }
    let reset = resets.into_iter().next().or_else(|| {
        let p = inputs().find(|p| p.2 == 1 && Some(&p.0) != clock.as_ref() && is_reset_name(&p.0))?;
        let n = p.0.to_lowercase();
        let n = n.strip_suffix("_i").unwrap_or(&n);
        Some((p.0.clone(), n.ends_with('n') || n.starts_with('n') || n.contains("_n_")))
    });

    // Pins: Tiny Tapeout port names, attributes in the source, then the user's choice
    let tt = ports.iter().any(|p| p.0 == "ui_in") && ports.iter().any(|p| p.0 == "uo_out");
    let oe = &m["ports"]["uio_oe"]["bits"];
    for (name, dir, width) in &ports {
        let is_input = dir == "input";
        if Some(name) == clock.as_ref() || reset.as_ref().is_some_and(|r| r.0 == *name) {
            continue;
        }
        let bit = |i: usize| if *width == 1 { name.clone() } else { format!("{name}[{i}]") };
        let base = match (name.as_str(), is_input) {
            ("ui_in", true) | ("uo_out", false) => Some(0),
            ("uio_out", false) => Some(8),
            _ => None,
        };
        if tt && name == "uio_oe" {
            settings.skip.extend((0..*width).map(bit));
            continue;
        }
        if let Some(base) = base {
            for i in 0..(*width).min(8) {
                settings.pins.insert(bit(i), base + i);
                if name == "uio_out" && tt && oe[i] == "0" {
                    settings.skip.push(bit(i));
                }
            }
        }
        let attrs = &m["netnames"][name]["attributes"];
        if let Some(text) = attrs.get("pin").or(attrs.get("pins")).and_then(attribute) {
            match parse_pins(&text, is_input) {
                Ok(p) if p.len() == *width => settings.pins.extend(p.iter().rev().enumerate().map(|(i, p)| (bit(i), *p))),
                Ok(p) => errors.push(Message::error(format!("port {name} has {width} bits, but `{text}` is {} pins", p.len()))),
                Err(e) => errors.push(Message::error(format!("port {name}: {e}"))),
            }
        }
        if is_input && attrs.get("rarely_changes").is_some() || user.static_ports.contains(name) {
            settings.static_ports.push(name.clone());
        }
    }
    let names: BTreeSet<String> =
        ports.iter().flat_map(|(n, _, w)| (0..*w).map(move |i| if *w == 1 { n.clone() } else { format!("{n}[{i}]") })).collect();
    settings.pins.extend(user.pins.iter().filter(|(k, _)| names.contains(*k)).map(|(k, v)| (k.clone(), *v)));
    if tt {
        let used = |port: &str| {
            let bits = m["ports"][port]["bits"].as_array().into_iter().flatten().filter_map(Value::as_u64);
            let outputs: BTreeSet<u64> = ports
                .iter()
                .filter(|p| p.1 == "output")
                .flat_map(|p| m["ports"][&p.0]["bits"].as_array().into_iter().flatten().filter_map(Value::as_u64))
                .collect();
            bits.into_iter().any(|b| outputs.contains(&b) || uses.iter().any(|(p, u)| *u == b && *p != "Y"))
        };
        if ports.iter().any(|p| p.0 == "uio_in") && used("uio_in") {
            messages.push(Message::new(Severity::Warning, "uio pins are outputs while the fabric runs, so uio_in reads as 0"));
        }
    }
    if errors.is_empty() { Ok(Probe { top: top.clone(), clock, reset, ports, settings, messages }) } else { Err(errors) }
}

/// Ways to build adders, counters and comparisons that suit the fabric's one-way wiring better than Yosys' default tree
/// of carries: `ripple.v` leaves the carry chain to ABC, `bits.v` makes one LUT per bit of it.
const RIPPLE: &str = r#"(* techmap_celltype = "$lcu" *)
module ufpga_ripple (P, G, CI, CO);
  parameter WIDTH = 2;
  input [WIDTH-1:0] P, G;
  input CI;
  output [WIDTH-1:0] CO;
  wire [WIDTH:0] c = {G | (P & c[WIDTH-1:0]), CI};
  assign CO = c[WIDTH:1];
endmodule
"#;
const BITS: &str = r#"(* techmap_celltype = "$alu" *)
module ufpga_alu (A, B, CI, BI, X, Y, CO);
  parameter A_SIGNED = 0;
  parameter B_SIGNED = 0;
  parameter A_WIDTH = 1;
  parameter B_WIDTH = 1;
  parameter Y_WIDTH = 1;
  input [A_WIDTH-1:0] A;
  input [B_WIDTH-1:0] B;
  input CI, BI;
  output [Y_WIDTH-1:0] X, Y, CO;
  wire [Y_WIDTH-1:0] a, b;
  wire [Y_WIDTH:0] c;
  \$pos #(.A_SIGNED(A_SIGNED), .A_WIDTH(A_WIDTH), .Y_WIDTH(Y_WIDTH)) ext_a (.A(A), .Y(a));
  \$pos #(.A_SIGNED(B_SIGNED), .A_WIDTH(B_WIDTH), .Y_WIDTH(Y_WIDTH)) ext_b (.A(B), .Y(b));
  assign c[0] = CI;
  genvar i;
  generate for (i = 0; i < Y_WIDTH; i = i + 1) begin : bits
    // majority of a, b ^ BI and the carry
    \$lut #(.WIDTH(4), .LUT(16'hB2E8)) carry (.A({BI, c[i], b[i], a[i]}), .Y(c[i+1]));
  end endgenerate
  assign X = a ^ b ^ {Y_WIDTH{BI}};
  assign Y = X ^ c[Y_WIDTH-1:0];
  assign CO = c[Y_WIDTH:1];
endmodule
"#;

/// Comparisons as the carry out of a subtraction, one LUT per bit. Yosys adds a test for equality.
const COMPARE: &str = r#"module ufpga_less (A, B, Y);
  parameter SIGNED = 0;
  parameter WIDTH = 1;
  input [WIDTH-1:0] A, B;
  output Y;
  wire [WIDTH-1:0] flip = SIGNED ? {1'b1, {WIDTH{1'b0}}} >> 1 : {WIDTH{1'b0}};
  wire [WIDTH-1:0] x, y, co;
  \$alu #(.A_SIGNED(0), .B_SIGNED(0), .A_WIDTH(WIDTH), .B_WIDTH(WIDTH), .Y_WIDTH(WIDTH))
    sub (.A(A ^ flip), .B(B ^ flip), .BI(1'b1), .CI(1'b1), .X(x), .Y(y), .CO(co));
  assign Y = ~co[WIDTH-1];
endmodule
@MODULES@"#;

/// The four comparison operators in terms of `ufpga_less`.
fn compare_map() -> String {
    let mut all = String::new();
    for (op, swap, not) in [("lt", false, false), ("gt", true, false), ("ge", false, true), ("le", true, true)] {
        let (a, b) = if swap { ("b", "a") } else { ("a", "b") };
        all += &format!(
            "(* techmap_celltype = \"${op}\" *)
module ufpga_{op} (A, B, Y);
  parameter A_SIGNED = 0;
  parameter B_SIGNED = 0;
  parameter A_WIDTH = 1;
  parameter B_WIDTH = 1;
  parameter Y_WIDTH = 1;
  localparam WIDTH = A_WIDTH > B_WIDTH ? A_WIDTH : B_WIDTH;
  input [A_WIDTH-1:0] A;
  input [B_WIDTH-1:0] B;
  output [Y_WIDTH-1:0] Y;
  wire [WIDTH-1:0] a, b;
  wire y;
  \\$pos #(.A_SIGNED(A_SIGNED), .A_WIDTH(A_WIDTH), .Y_WIDTH(WIDTH)) ext_a (.A(A), .Y(a));
  \\$pos #(.A_SIGNED(B_SIGNED), .A_WIDTH(B_WIDTH), .Y_WIDTH(WIDTH)) ext_b (.A(B), .Y(b));
  ufpga_less #(.SIGNED(A_SIGNED && B_SIGNED), .WIDTH(WIDTH)) less (.A({a}), .B({b}), .Y(y));
  assign Y = {not}y;
endmodule
",
            not = if not { "~" } else { "" }
        );
    }
    COMPARE.replace("@MODULES@", &all)
}

const AREA: &str = "-script +strash;ifraig;scorr;dc2;dc2;strash;dch,-f;if,-a;mfs2";

/// Ways to map every design: the starting point (`front`, or `chain` with its own comparisons), techmap and ABC options.
const VARIANTS: [(&str, &str, &str); 8] = [
    ("front", "techmap", "-lut 4"),
    ("front", "techmap", "-lut 4 {AREA}"),
    ("front", "techmap -map ripple.v; techmap", "-lut 4"),
    ("front", "techmap -map ripple.v; techmap", "-lut 4 {AREA}"),
    ("chain", "techmap -map ripple.v; techmap", "-lut 4 {AREA}"),
    ("chain", "techmap -map bits.v; techmap -D NOLUT", "-lut 4"),
    ("chain", "techmap -map bits.v; techmap -D NOLUT", "-lut 4 {AREA}"),
    ("front", "techmap -map ripple.v; techmap", "-lut 3"),
];

/// Synthesize a design. Errors come with whatever Yosys printed.
pub fn synthesize(sources: &[Source], user: &Settings) -> Result<Synthesis, (Vec<Message>, String)> {
    let mut log = String::new();
    match synthesize_inner(sources, user, &mut log) {
        Ok(s) => Ok(Synthesis { log, ..s }),
        Err(m) => Err((m, log)),
    }
}

fn synthesize_inner(sources: &[Source], user: &Settings, log: &mut String) -> Result<Synthesis, Vec<Message>> {
    let one = |m: Message| vec![m];
    let io = |e: std::io::Error| vec![Message::error(format!("cannot write temporary files: {e}"))];
    let dir = TempDir::new().map_err(io)?;
    let mut read = String::new();
    for (i, s) in sources.iter().enumerate() {
        let name = temp_name(i, s);
        std::fs::write(dir.0.join(&name), &s.text).map_err(io)?;
        // Files next to the source can be included. Yosys takes no spaces in this path, hence the link
        let parent = s.path.parent().filter(|p| p.is_absolute() && p.is_dir());
        let linked = parent.is_some_and(|p| std::os::unix::fs::symlink(p, dir.0.join(format!("inc{i}"))).is_ok());
        let include = if linked { format!(" -Iinc{i}") } else { String::new() };
        read += &format!("read_verilog{}{include} {name}\n", if name.ends_with(".sv") { " -sv" } else { "" });
    }
    let top = match &user.top {
        Some(t) if t.chars().all(|c| c.is_alphanumeric() || c == '_' || c == '$') => format!("-top {t}"),
        Some(t) => return Err(one(Message::error(format!("`{t}` is not a module name")))),
        None => "-auto-top".into(),
    };
    let elaborate = format!("{read}hierarchy -check {top}\nproc\nflatten\nopt_clean\n");

    let (text, ok) = run_yosys(&dir.0, "probe", &format!("{elaborate}write_json probe.json\n")).map_err(one)?;
    *log += &text;
    let mut messages = yosys_messages(&text, sources);
    if !ok {
        if messages.iter().all(|m| m.severity != Severity::Error) {
            messages.push(Message::error("Yosys failed; see the log"));
        }
        for m in &mut messages {
            if let Some(name) = m.text.strip_prefix("Latch inferred for signal `").and_then(|t| t.split('\'').next()) {
                let signal = name.rsplit('.').next().unwrap_or(name).to_string();
                m.at = m.at.take().filter(|a| a.1 > 0).or_else(|| find_assignment(&signal, sources));
                m.text = format!(
                    "`{signal}` keeps its old value in some branch of this always_comb, which makes a latch. \
                     Give it a value in every branch, or a default at the top"
                );
            }
        }
        return Err(messages);
    }
    let load = |name: &str| -> Result<Value, Vec<Message>> {
        let text = std::fs::read_to_string(dir.0.join(name)).map_err(io)?;
        serde_json::from_str(&text).map_err(|e| one(Message::error(format!("cannot read Yosys output: {e}"))))
    };
    let json = load("probe.json")?;
    let p = probe(&json, sources, user).map_err(|e| [messages.clone(), e].concat())?;
    messages.extend(p.messages.iter().cloned());

    // A wrapper that ties the reset off. Port names from Yosys may need escaping
    let esc = |n: &str| format!("\\{n} ");
    let tt = p.ports.iter().any(|q| q.0 == "ui_in") && p.ports.iter().any(|q| q.0 == "uo_out");
    let (mut decl, mut conn) = (vec![], vec![]);
    for (name, dir, width) in &p.ports {
        if let Some((_, low)) = p.reset.as_ref().filter(|r| r.0 == *name) {
            conn.push(format!(".{}(1'b{})", esc(name), *low as u8));
        } else if tt && (name == "ena" || name == "uio_in") {
            conn.push(format!(".{}({})", esc(name), if name == "ena" { "1'b1".into() } else { format!("{width}'d0") }));
        } else {
            decl.push(format!("{dir} [{}:0] {}", width - 1, esc(name)));
            conn.push(format!(".{}({})", esc(name), esc(name)));
        }
    }
    let wrap = format!("module ufpga_wrap({});\n{} top ({});\nendmodule\n", decl.join(", "), esc(&p.top), conn.join(", "));
    std::fs::write(dir.0.join("wrap.v"), wrap).map_err(io)?;
    std::fs::write(dir.0.join("ripple.v"), RIPPLE).map_err(io)?;
    std::fs::write(dir.0.join("bits.v"), BITS).map_err(io)?;
    std::fs::write(dir.0.join("compare.v"), compare_map()).map_err(io)?;
    let sim = match (&p.clock, &p.reset) {
        (Some(c), Some((r, low))) => {
            format!("sim -q -w -clock {c} -reset{} {r} -rstlen 20 -n 4 {}\n", if *low { "n" } else { "" }, p.top)
        }
        _ => String::new(),
    };
    let opt = "opt -nodffe -nosdff";
    let rest = |name: &str| {
        format!("alumacc\nshare\n{opt}\nmemory -nomap\nopt_clean\nmemory_map\n{opt} -undriven -fine\nwrite_rtlil {name}.il\n")
    };
    let front = format!(
        "{elaborate}{sim}read_verilog wrap.v\nhierarchy -top ufpga_wrap\nflatten\n{opt}\nwreduce\npeepopt\nopt_clean\n\
         write_rtlil start.il\n{}",
        rest("front")
    );
    let (text, ok) = run_yosys(&dir.0, "front", &front).map_err(one)?;
    *log += &text;
    if !ok {
        return Err([messages, yosys_messages(&text, sources)].concat());
    }
    // This one is a bonus: without it, the variants that start from it fail and the others go on
    run_yosys(&dir.0, "chain", &format!("read_rtlil start.il\ntechmap -map compare.v\n{}", rest("chain"))).map_err(one)?;
    let results: Vec<Result<(String, Netlist), Message>> = std::thread::scope(|s| {
        let threads: Vec<_> = VARIANTS
            .iter()
            .enumerate()
            .map(|(i, (start, map, abc))| {
                let (dir, p) = (&dir.0, &p);
                s.spawn(move || {
                    let abc = abc.replace("{AREA}", AREA);
                    let script = format!(
                        "read_rtlil {start}.il\n{map}\n{opt}\ndfflegalize -cell $_DFF_P_ 01\n{opt}\nabc {abc}\n\
                         opt_clean\nstat\nwrite_json map{i}.json\n"
                    );
                    let (text, ok) = run_yosys(dir, &format!("map{i}"), &script)?;
                    if !ok {
                        let m = yosys_messages(&text, &[]).into_iter().find(|m| m.severity == Severity::Error);
                        return Err(m.unwrap_or_else(|| Message::error("mapping to LUTs failed")));
                    }
                    let bad = |e: String| Message::error(e);
                    let json = std::fs::read(dir.join(format!("map{i}.json"))).map_err(|e| bad(e.to_string()))?;
                    let json: Value = serde_json::from_slice(&json).map_err(|e| bad(e.to_string()))?;
                    Ok((text, Netlist::from_yosys(&json["modules"]["ufpga_wrap"], &p.settings).map_err(bad)?))
                })
            })
            .collect();
        threads.into_iter().map(|t| t.join().unwrap_or_else(|_| Err(Message::error("internal error while mapping")))).collect()
    });
    let mut netlists: Vec<Netlist> = vec![];
    let mut first_error = None;
    let mut summary = String::from("\n");
    for ((start, map, abc), r) in VARIANTS.iter().zip(results) {
        let how = match &r {
            Ok((_, n)) => format!("{} LUTs", n.nodes.len()),
            Err(e) => e.to_string(),
        };
        summary += &format!("mapping {start}, `{map}`, `abc {abc}`: {how}\n");
        match r {
            Ok((text, net)) => {
                if netlists.is_empty() {
                    *log += &text;
                }
                if netlists.iter().all(|n| n.nodes != net.nodes) {
                    netlists.push(net);
                }
            }
            Err(e) => drop(first_error.get_or_insert(e)),
        }
    }
    *log += &summary;
    if netlists.is_empty() {
        messages.extend(first_error);
        return Err(messages);
    }
    netlists.sort_by_key(|n| n.nodes.len());

    let net = &netlists[0];
    check(net, &p, &mut messages)?;
    let bits = |n: &str, w: usize| (0..w).map(|i| if w == 1 { n.to_string() } else { format!("{n}[{i}]") }).collect::<Vec<_>>();
    let ports = p.ports.iter().flat_map(|(n, dir, w)| {
        let (is_input, is_static) = (dir == "input", p.settings.static_ports.contains(n));
        bits(n, *w).into_iter().map(move |name| PortBit { name, is_input, is_static })
    });
    let ports =
        ports.filter(|b| net.inputs.iter().any(|i| i.name == b.name) || net.outputs.iter().any(|o| o.name == b.name)).collect();
    Ok(Synthesis { top: p.top, clock: p.clock, reset: p.reset.map(|r| r.0), ports, netlists, messages, log: String::new() })
}

/// Limits of the chip that do not depend on placement.
fn check(net: &Netlist, p: &Probe, messages: &mut Vec<Message>) -> Result<(), Vec<Message>> {
    let mut errors = vec![];
    if net.outputs.is_empty() {
        errors.push(Message::error("the design drives no outputs, so nothing of it is left"));
    }
    if net.inputs.len() > N_UI {
        errors.push(Message::error(format!("the design has {} input bits; the chip has {N_UI} input pins", net.inputs.len())));
    }
    if net.outputs.len() > N_PIN {
        errors
            .push(Message::error(format!("the design has {} output bits; the chip has {N_PIN} output pins", net.outputs.len())));
    }
    let pinned = |list: Vec<(Option<usize>, &String)>, errors: &mut Vec<Message>| {
        for (i, a) in list.iter().enumerate() {
            if let Some(b) = list[..i].iter().find(|b| a.0.is_some() && a.0 == b.0) {
                errors.push(Message::error(format!("{} and {} are on the same pin", b.1, a.1)));
            }
        }
    };
    pinned(net.inputs.iter().map(|i| (i.pin, &i.name)).collect(), &mut errors);
    pinned(net.outputs.iter().map(|o| (o.pin, &o.name)).collect(), &mut errors);
    if !net.unreset.is_empty() && p.reset.is_some() {
        let some: Vec<_> = net.unreset.iter().take(4).cloned().collect();
        let more = if net.unreset.len() > 4 { ", ..." } else { "" };
        messages.push(Message::new(
            Severity::Info,
            format!("no reset value for {}{more}; on the chip they start at a fixed value", some.join(", ")),
        ));
    }
    if errors.is_empty() { Ok(()) } else { Err([messages.clone(), errors].concat()) }
}
