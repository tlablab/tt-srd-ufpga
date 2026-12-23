use std::path::PathBuf;
use std::process::ExitCode;
use ufpga_studio::export;
use ufpga_studio::fabric::{Fabric, GROUP, N};
use ufpga_studio::place::{Options, Placement, Progress, place, place_on};
use ufpga_studio::synth::{Settings, Source, synthesize};

const HELP: &str = "\
uFPGA Studio: from Verilog to a configured uFPGA

  ufpga-studio [FILE...]                 open the window, with these source files
  ufpga-studio build FILE... [OPTIONS]   synthesize and place without a window
  ufpga-studio compare FILE... [OPTIONS] place each file on this chip and on a fabric with
                                         wires between its groups, which is only a model

Options of build:
  -o FILE        write the configuration: .h for a C table, anything else for hex text
  --top NAME     top module (found automatically)
  --rarely-changes PORT
                 the design may use an old value of this input for a few clocks
                 after it changes, which makes placing easier (repeatable)
  --free-pins    ignore the pins given in the source
  --latency N    most clocks that the outputs may be late (default 20)
  --jumpers N    most wires from output pins back to input pins (default 4)
  --time SECS    longest time to search for a placement (default 30)

Options of compare: --time, and
  --groups N     groups of four CLBs in the model (default 10, about what fits the tile)
";

fn main() -> ExitCode {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let result = match args.first().map(String::as_str) {
        Some("-h" | "--help" | "help") => {
            print!("{HELP}");
            Ok(())
        }
        Some("build") => build(&args[1..]),
        Some("compare") => compare(&args[1..]),
        #[cfg(feature = "gui")]
        _ => ufpga_studio::gui::run(args.iter().map(PathBuf::from).collect()),
        #[cfg(not(feature = "gui"))]
        _ => Err("this copy was made without the window; see --help".into()),
    };
    match result {
        Ok(()) => ExitCode::SUCCESS,
        Err(e) => {
            eprintln!("error: {e}");
            ExitCode::FAILURE
        }
    }
}

fn build(args: &[String]) -> Result<(), String> {
    let (mut files, mut settings, mut options) = (vec![], Settings::default(), Options::default());
    let (mut output, mut free_pins) = (None, false);
    let mut args = args.iter();
    while let Some(a) = args.next() {
        let mut value = || args.next().ok_or_else(|| format!("{a} needs a value"));
        let number = |v: &String| v.parse::<f32>().map_err(|_| format!("{a} needs a number, not `{v}`"));
        match a.as_str() {
            "-o" => output = Some(PathBuf::from(value()?)),
            "--top" => settings.top = Some(value()?.clone()),
            "--rarely-changes" => drop(settings.static_ports.insert(value()?.clone())),
            "--free-pins" => free_pins = true,
            "--latency" => options.max_latency = (number(value()?)? as usize).min(60),
            "--jumpers" => options.max_jumpers = (number(value()?)? as usize).min(8),
            "--time" => options.seconds = number(value()?)?.clamp(0.5, 3600.0),
            _ if a.starts_with('-') => return Err(format!("unknown option {a}; see --help")),
            _ => files.push(Source::read(a.as_ref())?),
        }
    }
    if files.is_empty() {
        return Err("no source files; see --help".into());
    }
    let s = synthesize(&files, &settings).map_err(|(messages, _)| {
        messages.iter().for_each(|m| eprintln!("{m}"));
        "synthesis failed".to_string()
    })?;
    s.messages.iter().for_each(|m| eprintln!("{m}"));
    let netlists: Vec<_> = if free_pins { s.netlists.iter().map(|n| n.without_pins()).collect() } else { s.netlists };
    let p = place(&netlists, &options, &Progress::default())?;
    println!("{}: {} of {N} CLBs ({} pass signals on), found in {:.1} s", s.top, p.used(), p.relays(), p.seconds);
    println!("outputs are {} clocks late, {} jumper wires", p.latency, p.jumpers.len());
    export::pin_report(&p).iter().for_each(|l| println!("  {l}"));
    if let Some(path) = output {
        let c = path.extension().is_some_and(|e| e == "h");
        let text = if c { export::c_header(&p, &s.top) } else { export::hex(&p, &s.top) };
        std::fs::write(&path, text).map_err(|e| format!("{}: {e}", path.display()))?;
        println!("wrote {}", path.display());
    }
    Ok(())
}

/// Place every file, a design each, on this chip and on [`Fabric::clusters`].
fn compare(args: &[String]) -> Result<(), String> {
    let (mut files, mut groups, mut options) = (vec![], 10, Options::default());
    let mut args = args.iter();
    while let Some(a) = args.next() {
        let mut number = || {
            let v = args.next().ok_or_else(|| format!("{a} needs a value"))?;
            v.parse::<f32>().map_err(|_| format!("{a} needs a number, not `{v}`"))
        };
        match a.as_str() {
            "--groups" => groups = (number()? as usize).clamp(2, N / GROUP),
            "--time" => options.seconds = number()?.clamp(0.5, 3600.0),
            _ if a.starts_with('-') => return Err(format!("unknown option {a}; see --help")),
            _ => files.push(Source::read(a.as_ref())?),
        }
    }
    if files.is_empty() {
        return Err("no source files; see --help".into());
    }
    let fabrics = [Fabric::chip(), Fabric::clusters(groups)];
    println!(
        "late: clocks that the outputs come late. wires: jumpers outside the chip. path: most LUTs in a row in one clock.\n"
    );
    println!("{:16} {:>4}   {:29}   model with {groups} groups", "", "", "this chip");
    let head = format!("{:>5} {:>6} {:>5} {:>5} {:>4}", "CLBs", "", "late", "wires", "path");
    println!("{:16} {:>4}   {head}   {head}", "design", "LUTs");
    for file in files {
        let name = file.name();
        let s = synthesize(&[file], &Settings::default()).map_err(|(messages, _)| {
            messages.iter().for_each(|m| eprintln!("{m}"));
            format!("{name}: synthesis failed")
        })?;
        let least = s.netlists.iter().map(|n| n.nodes.len()).min().unwrap_or(0);
        let show = |p: &Placement| {
            let share = format!("({}%)", (100 * p.used()).div_ceil(p.fabric.clbs));
            format!("{:5} {share:>6} {:5} {:5} {:4}", p.used(), p.latency, p.jumpers.len(), p.longest_path().0)
        };
        let results = fabrics.iter().map(|f| match place_on(f, &s.netlists, &options, &Progress::default()) {
            Ok(p) => show(&p),
            Err(_) => format!("{:29}", " does not fit"),
        });
        println!("{:16} {least:4}   {}", s.top, results.collect::<Vec<_>>().join("   "));
    }
    Ok(())
}
