//! Mistakes must be reported in terms of the user's source, and files must be found where they are.

use ufpga_studio::place::{Options, Progress, place};
use ufpga_studio::synth::{Settings, Severity, Source, synthesize};

fn source(text: &str) -> Source {
    Source { path: "design.sv".into(), text: text.into() }
}

/// The error for a source, as `line: text`.
fn error(text: &str) -> String {
    let (messages, _) = synthesize(&[source(text)], &Settings::default()).expect_err("this source must be refused");
    let e = messages.iter().find(|m| m.severity == Severity::Error).expect("an error among the messages");
    format!("{}: {}", e.at.as_ref().map_or(0, |a| a.1), e.text)
}

#[track_caller]
fn expect(text: &str, line: usize, words: &[&str]) {
    let e = error(text);
    assert!(e.starts_with(&format!("{line}: ")), "wrong line: {e}");
    words.iter().for_each(|w| assert!(e.contains(w), "`{w}` is missing in: {e}"));
    assert!(!e.contains("src0") && !e.contains("TOK_"), "internal names in: {e}");
}

#[test]
fn syntax_error() {
    expect("module t(input logic a, output logic b);\n  assign b = a\nendmodule\n", 3, &["syntax error", "`endmodule`", "`;`"]);
}

#[test]
fn unsupported_words() {
    let function = "module t(input logic a, output logic q);\n  function automatic logic f(input logic x);\n    return !x;\n  endfunction\n  assign q = f(a);\nendmodule\n";
    expect(function, 3, &["`return`", "function's name"]);
    expect("module t(input logic [2:0] a, output logic q);\n  assign q = a inside {3, 5};\nendmodule\n", 2, &["`inside`"]);
    expect(
        "package p; endpackage\nmodule t import p::*; (input logic a, output logic q);\n  assign q = a;\nendmodule\n",
        2,
        &["`import`"],
    );
}

#[test]
fn latch() {
    expect("module t(input logic a, e, output logic b);\n  always_comb\n    if (e) b = a;\nendmodule\n", 3, &["`b`", "latch"]);
    expect("module t(input a, e, output reg b);\n  always @*\n    if (e) b = a;\nendmodule\n", 2, &["latch"]);
}

#[test]
fn clocks() {
    expect(
        "module t(input logic clk, output logic q);\n  logic d;\n  always_ff @(posedge clk) d <= ~d;\n  always_ff @(posedge d) q <= ~q;\nendmodule\n",
        4,
        &["clock"],
    );
    expect("module t(input logic clk, output logic q);\n  always_ff @(negedge clk) q <= ~q;\nendmodule\n", 2, &["falling"]);
    expect(
        "module t(input logic a, b, d, output logic p, q);\n  always_ff @(posedge a) p <= d;\n  always_ff @(posedge b) q <= d;\nendmodule\n",
        3,
        &["clock"],
    );
}

#[test]
fn too_big() {
    let text = "module t(input logic clk, input logic [3:0] a, output logic [3:0] q);\n  logic [3:0] m [0:63];\n  logic [5:0] n;\n  \
                always_ff @(posedge clk) begin n <= n + 1'b1; m[n] <= a; q <= m[~n]; end\nendmodule\n";
    let s = synthesize(&[source(text)], &Settings::default()).unwrap();
    let e = place(&s.netlists, &Options::default(), &Progress::default()).expect_err("256 bits of memory do not fit");
    assert!(e.contains("LUTs") && e.contains("57"), "{e}");
    let e = error("module t(input logic [8:0] a, output logic q);\n  assign q = ^a;\nendmodule\n");
    assert!(e.contains('8') && e.contains("input"), "{e}");
}

#[test]
fn includes_and_several_files() {
    let dir = std::env::temp_dir().join(format!("ufpga include {}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    std::fs::write(dir.join("width.svh"), "`define WIDTH 3\n").unwrap();
    std::fs::write(
        dir.join("top.sv"),
        "`include \"width.svh\"\nmodule top(input logic [`WIDTH-1:0] a, output logic q);\n  low u(.a, .q);\nendmodule\n",
    )
    .unwrap();
    std::fs::write(dir.join("low.sv"), "module low(input logic [2:0] a, output logic q);\n  assign q = &a;\nendmodule\n")
        .unwrap();
    let files = ["top.sv", "low.sv"].map(|f| Source::read(&dir.join(f)).unwrap());
    let s = synthesize(&files, &Settings::default());
    std::fs::remove_dir_all(&dir).unwrap();
    let s = s.unwrap_or_else(|(m, log)| panic!("{m:?}\n{log}"));
    assert_eq!((s.top.as_str(), s.netlists[0].inputs.len(), s.netlists[0].nodes.len()), ("top", 3, 1));
}
