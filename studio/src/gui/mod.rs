//! The window: source on the left, the fabric in the middle, pins and details on the right, waves below.

mod canvas;
mod editor;
mod panels;
mod theme;
mod waves;

use crate::export;
use crate::fabric::{N, Values};
use crate::place::{Options, Placement, Progress, place};
use crate::session::{Glow, Session};
use crate::synth::{Message, PortBit, Settings, Severity, Source, Synthesis, synthesize};
use canvas::{View, Wires};
use eframe::egui::{self, Align, Color32, Key, KeyboardShortcut, Layout, Modifiers, Panel, RichText, Ui, vec2};
use std::path::PathBuf;
use std::sync::atomic::Ordering::Relaxed;
use std::sync::{Arc, mpsc};
use std::time::{Duration, Instant};
use theme::*;

pub const EXAMPLES: &[(&str, &str, &str)] = &[
    ("Counter", "counter.sv", include_str!("../../examples/counter.sv")),
    ("7-segment digit", "digit.sv", include_str!("../../examples/digit.sv")),
    ("PWM", "pwm.sv", include_str!("../../examples/pwm.sv")),
    ("Running light", "running_light.sv", include_str!("../../examples/running_light.sv")),
    ("Traffic light", "traffic_light.sv", include_str!("../../examples/traffic_light.sv")),
    ("Combination lock", "lock.sv", include_str!("../../examples/lock.sv")),
    ("Serial sender", "uart_hello.sv", include_str!("../../examples/uart_hello.sv")),
    ("Random bits (LFSR)", "random.sv", include_str!("../../examples/random.sv")),
    ("Adder", "adder.sv", include_str!("../../examples/adder.sv")),
    ("Slow blinker (40-bit)", "blinker.sv", include_str!("../../examples/blinker.sv")),
];

const NEW_FILE: &str = "module top (
  input  logic       clk,
  input  logic       rst_n,
  input  logic [3:0] in,
  output logic [3:0] out
);

  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) out <= '0;
    else        out <= in;

endmodule
";

pub fn run(files: Vec<PathBuf>) -> Result<(), String> {
    let sources = files.iter().map(|f| Source::read(f)).collect::<Result<Vec<_>, _>>()?;
    let options = eframe::NativeOptions {
        viewport: egui::ViewportBuilder::default()
            .with_title("uFPGA Studio")
            .with_inner_size([1500.0, 920.0])
            .with_min_inner_size([1150.0, 640.0]),
        ..Default::default()
    };
    eframe::run_native("ufpga-studio", options, Box::new(|cc| Ok(Box::new(Studio::new(&cc.egui_ctx, sources)))))
        .map_err(|e| e.to_string())
}

struct File {
    source: Source,
    /// The text as it was loaded or last saved.
    original: String,
    on_disk: bool,
    cache: editor::Cache,
}

impl File {
    fn new(source: Source, on_disk: bool) -> Self {
        Self { original: source.text.clone(), source, on_disk, cache: Default::default() }
    }

    fn dirty(&self) -> bool {
        self.source.text != self.original
    }
}

/// A file dialog, which runs in its own thread so that the window stays alive.
struct Dialog {
    answer: mpsc::Receiver<Option<Vec<PathBuf>>>,
    then: Then,
}

enum Then {
    Open,
    Save(usize),
    Export(String),
}

/// What waits for the user's word on unsaved changes.
enum Pending {
    Load(Vec<File>),
    Close,
}

/// Messages from the build thread.
enum News {
    Synthesized(Box<Synthesis>),
    Placed(Box<Placement>),
    Failed(Vec<Message>, Option<String>),
}

struct Job {
    news: mpsc::Receiver<News>,
    progress: Arc<Progress>,
    placing: bool,
    start: Instant,
}

#[derive(Clone, Copy, PartialEq)]
enum Tab {
    Source,
    Pins,
    Settings,
    Log,
}

pub struct Studio {
    files: Vec<File>,
    file: usize,
    tab: Tab,
    settings: Settings,
    options: Options,
    free_pins: bool,
    job: Option<Job>,
    /// The sources and settings changed since the last build.
    stale: bool,
    messages: Vec<Message>,
    log: String,
    top: String,
    ports: Vec<PortBit>,
    session: Option<Session>,
    glow: Glow,
    selected: Option<usize>,
    view: View,
    waves: waves::Waves,
    /// Clock that is looked at, if not the present one.
    cursor: Option<u64>,
    running: bool,
    /// Clocks per second, as a power of ten.
    speed: f32,
    /// Fraction of a clock still to be run.
    owed: f64,
    /// Clocks and time since the real speed was last worked out, and that speed.
    measure: (u64, f64, f64),
    seven: bool,
    scroll_to: Option<usize>,
    notice: Option<(String, Instant)>,
    dialog: Option<Dialog>,
    pending: Option<Pending>,
    /// Save everything, then do what is pending.
    saving: bool,
    /// The user agreed to lose changes by closing the window.
    closing: bool,
    focused: bool,
}

impl Studio {
    pub fn new(ctx: &egui::Context, sources: Vec<Source>) -> Self {
        theme::apply(ctx);
        let mut files: Vec<File> = sources.into_iter().map(|s| File::new(s, true)).collect();
        if files.is_empty() {
            files.push(Self::example(0));
        }
        let mut studio = Self {
            files,
            file: 0,
            tab: Tab::Source,
            settings: Settings::default(),
            options: Options::default(),
            free_pins: false,
            job: None,
            stale: true,
            messages: vec![],
            log: String::new(),
            top: String::new(),
            ports: vec![],
            session: None,
            glow: Glow::default(),
            selected: None,
            view: View::default(),
            waves: Default::default(),
            cursor: None,
            running: false,
            speed: 0.9,
            owed: 0.0,
            measure: (0, 0.0, 0.0),
            seven: false,
            scroll_to: None,
            notice: None,
            dialog: None,
            pending: None,
            saving: false,
            closing: false,
            focused: true,
        };
        studio.build(ctx);
        studio
    }

    fn example(i: usize) -> File {
        let (_, name, text) = EXAMPLES[i];
        File::new(Source { path: name.into(), text: text.into() }, false)
    }

    /// Replace all files, once unsaved changes are dealt with.
    fn load(&mut self, ctx: &egui::Context, files: Vec<File>) {
        if self.files.iter().any(File::dirty) {
            self.pending = Some(Pending::Load(files));
            return;
        }
        self.replace(ctx, files);
    }

    fn replace(&mut self, ctx: &egui::Context, files: Vec<File>) {
        self.files = files;
        self.file = 0;
        self.tab = Tab::Source;
        self.settings = Settings::default();
        self.free_pins = false;
        self.build(ctx);
    }

    pub fn load_example(&mut self, ctx: &egui::Context, i: usize) {
        self.load(ctx, vec![Self::example(i)]);
    }

    pub fn building(&self) -> bool {
        self.job.is_some()
    }

    // For tests, which cannot see the window
    pub fn latency(&self) -> Option<usize> {
        self.session.as_ref().map(|s| s.placement.latency)
    }

    pub fn pins(&self) -> Option<u16> {
        self.session.as_ref().map(|s| s.now().pins)
    }

    pub fn output(&self, port: &str) -> Option<u32> {
        let s = self.session.as_ref()?;
        let p = s.ports.iter().find(|p| p.name == port && !p.is_input)?;
        Some(Session::port_value(p, &s.now()))
    }

    pub fn set_input(&mut self, port: &str, value: u32) {
        if let Some(s) = &mut self.session
            && let Some(i) = s.ports.iter().position(|p| p.name == port && p.is_input)
        {
            s.set_port(i, value);
        }
    }

    pub fn session_mut(&mut self) -> Option<&mut Session> {
        self.session.as_mut()
    }

    pub fn set_speed(&mut self, hz: f64) {
        self.speed = hz.log10() as f32;
    }

    pub fn clock(&self) -> Option<u64> {
        self.session.as_ref().map(|s| s.clock)
    }

    /// How bright the first bit of an output is shown.
    pub fn brightness(&self, port: &str) -> Option<f32> {
        let p = self.session.as_ref()?.ports.iter().find(|p| p.name == port && !p.is_input)?;
        Some(self.glow.pins[p.pins[0]?])
    }

    pub fn source(&self) -> &str {
        &self.files[self.file].source.text
    }

    pub fn set_source(&mut self, text: &str) {
        self.files[self.file].source.text = text.into();
        self.stale = true;
    }

    pub fn select(&mut self, clb: Option<usize>) {
        self.selected = clb;
    }

    pub fn problems(&self) -> Vec<String> {
        self.messages.iter().map(|m| m.to_string()).collect()
    }

    fn build(&mut self, ctx: &egui::Context) {
        if let Some(j) = &self.job {
            j.progress.cancel.store(true, Relaxed);
        }
        let (tx, news) = mpsc::channel();
        let progress = Arc::new(Progress::default());
        let (sources, settings, options) =
            (self.files.iter().map(|f| f.source.clone()).collect::<Vec<_>>(), self.settings.clone(), self.options);
        let (free, p, ctx) = (self.free_pins, progress.clone(), ctx.clone());
        std::thread::spawn(move || {
            let send = |n: News| {
                let _ = tx.send(n);
                ctx.request_repaint();
            };
            match synthesize(&sources, &settings) {
                Err((m, log)) => send(News::Failed(m, Some(log))),
                Ok(s) => {
                    let mut netlists = s.netlists.clone();
                    if free {
                        // Pins chosen by hand stay
                        for n in &mut netlists {
                            n.inputs.iter_mut().for_each(|i| i.pin = settings.pins.get(&i.name).copied());
                            n.outputs.iter_mut().for_each(|o| o.pin = settings.pins.get(&o.name).copied());
                        }
                    }
                    send(News::Synthesized(Box::new(s)));
                    match place(&netlists, &options, &p) {
                        Ok(p) => send(News::Placed(Box::new(p))),
                        Err(e) => send(News::Failed(vec![Message::error(e)], None)),
                    }
                }
            }
        });
        self.job = Some(Job { news, progress, placing: false, start: Instant::now() });
        self.stale = false;
        self.messages.clear();
    }

    /// Take in what the build thread has to say.
    fn listen(&mut self) {
        while let Some(job) = &mut self.job {
            match job.news.try_recv() {
                Ok(News::Synthesized(s)) => {
                    job.placing = true;
                    self.messages = s.messages.clone();
                    self.log = s.log.clone();
                    self.top = s.top.clone();
                    self.ports = s.ports.clone();
                }
                Ok(News::Placed(p)) => {
                    let ui = self
                        .session
                        .as_ref()
                        .filter(|s| s.placement.net.inputs.len() == p.net.inputs.len())
                        .map(Self::input_values);
                    let mut s = Session::new(*p);
                    // Keep the switches where they were
                    for (name, value) in ui.into_iter().flatten() {
                        if let Some(i) = s.ports.iter().position(|q| q.is_input && q.name == name) {
                            s.set_port(i, value);
                        }
                    }
                    self.glow = Self::still(&s.now());
                    self.session = Some(s);
                    self.waves.probes.clear();
                    self.waves.start = None;
                    self.cursor = None;
                    self.selected = None;
                    // A digit fits if some port is on uo_out[6:0] in order
                    let ports = &self.session.as_ref().unwrap().ports;
                    self.seven = ports.iter().any(|p| !p.is_input && p.pins.len() >= 7 && (0..7).all(|i| p.pins[i] == Some(i)));
                    self.job = None;
                }
                Ok(News::Failed(m, log)) => {
                    // The old design would not match the source any more
                    self.session = None;
                    self.running = false;
                    self.messages.extend(m);
                    self.log = log.unwrap_or(std::mem::take(&mut self.log));
                    self.job = None;
                }
                Err(mpsc::TryRecvError::Empty) => break,
                Err(mpsc::TryRecvError::Disconnected) => {
                    self.messages.push(Message::error("the build stopped unexpectedly; this is a bug in uFPGA Studio"));
                    self.job = None;
                }
            }
        }
    }

    fn input_values(s: &Session) -> Vec<(String, u32)> {
        let v = s.now();
        s.ports.iter().filter(|p| p.is_input).map(|p| (p.name.clone(), Session::port_value(p, &v))).collect()
    }

    /// Brightness when nothing moves.
    fn still(v: &Values) -> Glow {
        let f = |b: bool| b as u8 as f32;
        Glow { lut: v.lut.map(f), q: v.q.map(f), pins: std::array::from_fn(|i| (v.pins >> i & 1) as f32) }
    }

    fn step(&mut self, n: usize) {
        if let Some(s) = &mut self.session {
            (0..n).for_each(|_| s.step());
            s.glow();
            self.cursor = None;
        }
    }

    /// Run the clock for the time since the last frame.
    fn advance(&mut self, ctx: &egui::Context) {
        let Some(s) = &mut self.session else { return };
        if !self.running {
            return;
        }
        let dt = ctx.input(|i| i.stable_dt).min(0.1) as f64;
        let rate = 10f64.powf(self.speed as f64);
        self.owed = (self.owed + dt * rate).min(rate * 0.2 + 1.0);
        let start = Instant::now();
        let mut done = 0;
        while self.owed >= 1.0 {
            s.step();
            self.owed -= 1.0;
            done += 1;
            // Leave time to draw
            if done % 256 == 0 && start.elapsed() > Duration::from_millis(11) {
                self.owed = 0.0;
            }
        }
        self.measure.0 += done;
        self.measure.1 += dt;
        if self.measure.1 > 0.5 {
            self.measure = (0, 0.0, self.measure.0 as f64 / self.measure.1);
        }
        if rate < 40.0 {
            s.glow();
            ctx.request_repaint_after(Duration::from_secs_f64(((1.0 - self.owed) / rate).clamp(0.004, 0.1)));
        } else {
            // Average over what happened since the last frame, and smooth it as the eye would
            if let Some(g) = s.glow() {
                let ease = |a: &mut f32, b: f32| *a += (b - *a) * 0.35;
                self.glow.lut.iter_mut().zip(g.lut).for_each(|(a, b)| ease(a, b));
                self.glow.q.iter_mut().zip(g.q).for_each(|(a, b)| ease(a, b));
                self.glow.pins.iter_mut().zip(g.pins).for_each(|(a, b)| ease(a, b));
            }
            ctx.request_repaint();
        }
    }

    fn shortcuts(&mut self, ui: &Ui) {
        let ctx = ui.ctx().clone();
        let cmd = |k: Key| ctx.input_mut(|i| i.consume_shortcut(&KeyboardShortcut::new(Modifiers::COMMAND, k)));
        if cmd(Key::B) || cmd(Key::Enter) {
            self.build(&ctx);
        }
        if cmd(Key::S) {
            self.save(&ctx, self.file, false);
        }
        if cmd(Key::O) {
            self.open(&ctx);
        }
        if ctx.memory(|m| m.focused().is_some()) || self.session.is_none() {
            return;
        }
        let key = |k: Key| ctx.input_mut(|i| i.consume_key(Modifiers::NONE, k));
        if key(Key::Space) {
            self.running = !self.running;
            self.cursor = None;
        }
        if key(Key::ArrowRight) {
            self.running = false;
            match self.cursor {
                Some(c) => self.cursor = self.session.as_ref().filter(|s| c + 1 < s.clock).map(|_| c + 1),
                None => self.step(1),
            }
        }
        if key(Key::ArrowLeft) {
            self.running = false;
            if let Some(s) = &self.session {
                self.cursor = Some(self.cursor.unwrap_or(s.clock).saturating_sub(1).max(s.oldest())).filter(|c| *c < s.clock);
            }
        }
        if key(Key::R) {
            self.reset();
        }
        if key(Key::Escape) {
            (self.selected, self.cursor) = (None, None);
        }
    }

    fn reset(&mut self) {
        if let Some(s) = &mut self.session {
            s.reset();
        }
        (self.cursor, self.waves.start, self.owed) = (None, None, 0.0);
    }

    fn say(&mut self, text: impl Into<String>) {
        self.notice = Some((text.into(), Instant::now()));
    }

    /// Show a file dialog; `answered` takes the result.
    fn ask(&mut self, ctx: &egui::Context, then: Then, show: impl FnOnce() -> Option<Vec<PathBuf>> + Send + 'static) {
        let (tx, answer) = mpsc::channel();
        let ctx = ctx.clone();
        std::thread::spawn(move || {
            let _ = tx.send(show());
            ctx.request_repaint();
        });
        self.dialog = Some(Dialog { answer, then });
    }

    fn open(&mut self, ctx: &egui::Context) {
        self.ask(ctx, Then::Open, || rfd::FileDialog::new().add_filter("Verilog", &["sv", "v", "svh", "vh"]).pick_files());
    }

    fn save(&mut self, ctx: &egui::Context, i: usize, ask: bool) {
        let f = &self.files[i];
        if f.on_disk && !ask {
            return self.write(i, f.source.path.clone());
        }
        let dialog = rfd::FileDialog::new().set_file_name(f.source.name()).add_filter("Verilog", &["sv", "v"]);
        self.ask(ctx, Then::Save(i), || dialog.save_file().map(|p| vec![p]));
    }

    fn write(&mut self, i: usize, path: PathBuf) {
        let f = &mut self.files[i];
        match std::fs::write(&path, &f.source.text) {
            Ok(()) => {
                f.original = f.source.text.clone();
                f.on_disk = true;
                f.source.path = path.clone();
                self.say(format!("Saved {}", path.display()));
            }
            Err(e) => {
                self.saving = false;
                self.say(format!("Not saved: {}: {e}", path.display()));
            }
        }
    }

    fn export(&mut self, ctx: &egui::Context, c: bool) {
        let Some(s) = &self.session else { return };
        let text = if c { export::c_header(&s.placement, &self.top) } else { export::hex(&s.placement, &self.top) };
        let dialog = rfd::FileDialog::new().set_file_name(format!("{}.{}", self.top, if c { "h" } else { "hex" }));
        self.ask(ctx, Then::Export(text), || dialog.save_file().map(|p| vec![p]));
    }

    /// Go on after a file dialog.
    fn answered(&mut self, ctx: &egui::Context) {
        let Some(answer) = self.dialog.as_ref().and_then(|d| match d.answer.try_recv() {
            Ok(a) => Some(a),
            Err(mpsc::TryRecvError::Empty) => None,
            Err(mpsc::TryRecvError::Disconnected) => Some(None),
        }) else {
            return;
        };
        let then = self.dialog.take().unwrap().then;
        let Some(paths) = answer.filter(|a| !a.is_empty()) else {
            // Dismissed: nothing is saved, so nothing is replaced either
            self.saving = false;
            return;
        };
        match then {
            Then::Open => match paths.iter().map(|p| Source::read(p)).collect::<Result<Vec<_>, _>>() {
                Ok(s) => self.load(ctx, s.into_iter().map(|s| File::new(s, true)).collect()),
                Err(e) => self.say(e),
            },
            Then::Save(i) => self.write(i, paths[0].clone()),
            Then::Export(text) => match std::fs::write(&paths[0], text) {
                Ok(()) => self.say(format!("Wrote {}", paths[0].display())),
                Err(e) => self.say(format!("{}: {e}", paths[0].display())),
            },
        }
    }

    /// Ask before unsaved changes are lost.
    fn guard_changes(&mut self, ctx: &egui::Context) {
        if ctx.input(|i| i.viewport().close_requested()) && !self.closing && self.files.iter().any(File::dirty) {
            ctx.send_viewport_cmd(egui::ViewportCommand::CancelClose);
            self.pending = Some(Pending::Close);
        }
        if self.pending.is_none() {
            return;
        }
        let mut go = false;
        if self.saving {
            if self.dialog.is_none() {
                match self.files.iter().position(File::dirty) {
                    Some(i) => self.save(ctx, i, false),
                    None => go = true,
                }
            }
        } else {
            egui::Modal::new(egui::Id::unique("unsaved")).show(ctx, |ui| {
                ui.set_width(330.0);
                let names: Vec<String> = self.files.iter().filter(|f| f.dirty()).map(|f| f.source.name()).collect();
                ui.label(RichText::new(format!("Save changes to {}?", names.join(", "))).heading());
                ui.add_space(8.0);
                ui.horizontal(|ui| {
                    self.saving = ui.add(egui::Button::new("Save").fill(ACCENT)).clicked();
                    go = ui.button("Discard changes").clicked();
                    if ui.button("Cancel").clicked() || ui.input(|i| i.key_pressed(Key::Escape)) {
                        self.pending = None;
                    }
                });
            });
        }
        if go {
            self.saving = false;
            match self.pending.take() {
                Some(Pending::Load(files)) => self.replace(ctx, files),
                Some(Pending::Close) => {
                    self.closing = true;
                    ctx.send_viewport_cmd(egui::ViewportCommand::Close);
                }
                None => {}
            }
        }
    }

    /// Take over changes made in another editor, when the user comes back to this window.
    fn reload(&mut self, ctx: &egui::Context) {
        let focused = ctx.input(|i| i.focused);
        if focused && !self.focused {
            for i in 0..self.files.len() {
                let f = &mut self.files[i];
                let Some(text) = f.on_disk.then(|| std::fs::read_to_string(&f.source.path).ok()).flatten() else { continue };
                if text == f.original {
                    continue;
                }
                let name = f.source.name();
                if f.dirty() {
                    self.say(format!("{name} also changed on disk; saving here will overwrite that"));
                } else {
                    f.source.text = text.clone();
                    f.original = text;
                    self.say(format!("Reloaded {name}"));
                    self.stale = true;
                }
            }
        }
        self.focused = focused;
    }

    // -----------------------------------------------------------------------------------------------------------------

    fn top_bar(&mut self, ui: &mut Ui) {
        ui.horizontal_centered(|ui| {
            let ctx = ui.ctx().clone();
            ui.label(RichText::new("uFPGA").size(17.0).strong().color(LUT));
            ui.label(RichText::new("Studio").size(17.0).color(TEXT));
            ui.add_space(10.0);
            ui.menu_button("File", |ui| {
                let item = |ui: &mut Ui, text: &str, keys: &str| ui.add(egui::Button::new(text).shortcut_text(keys)).clicked();
                if item(ui, "New", "") {
                    self.load(&ctx, vec![File::new(Source { path: "top.sv".into(), text: NEW_FILE.into() }, false)]);
                }
                if item(ui, "Open...", "Ctrl+O") {
                    self.open(&ctx);
                }
                if item(ui, "Save", "Ctrl+S") {
                    self.save(&ctx, self.file, false);
                }
                if item(ui, "Save as...", "") {
                    self.save(&ctx, self.file, true);
                }
                ui.separator();
                ui.add_enabled_ui(self.session.is_some(), |ui| {
                    if item(ui, "Export bitstream (hex)...", "") {
                        self.export(&ctx, false);
                    }
                    if item(ui, "Export bitstream (C header)...", "") {
                        self.export(&ctx, true);
                    }
                    if item(ui, "Copy bitstream", "")
                        && let Some(s) = &self.session
                    {
                        ctx.copy_text(export::hex(&s.placement, &self.top));
                        self.say("Bitstream copied");
                    }
                });
            });
            ui.menu_button("Examples", |ui| {
                for (i, (title, _, _)) in EXAMPLES.iter().enumerate() {
                    if ui.button(*title).clicked() {
                        self.load_example(&ctx, i);
                    }
                }
            });
            ui.add_space(6.0);
            if self.job.is_some() {
                let found = self.job.as_ref().is_some_and(|j| j.progress.open.load(Relaxed) == 1);
                let (text, tip) =
                    if found { ("Use it now", "Take the best placement so far") } else { ("Stop", "Give up on this build") };
                if ui.button(text).on_hover_text(tip).clicked()
                    && let Some(j) = &self.job
                {
                    j.progress.cancel.store(true, Relaxed);
                }
            } else {
                let build = egui::Button::new(RichText::new("Build").color(Color32::WHITE)).fill(if self.stale {
                    ACCENT
                } else {
                    mix(RAISED, ACCENT, 0.45)
                });
                if ui.add(build).on_hover_text("Synthesize and place the design (Ctrl+B)").clicked() {
                    self.build(&ctx);
                }
            }
            self.status(ui);
        });
    }

    fn status(&self, ui: &mut Ui) {
        ui.add_space(4.0);
        if let Some(j) = &self.job {
            ui.add(egui::Spinner::new().size(15.0));
            let (runs, open) = (j.progress.runs.load(Relaxed), j.progress.open.load(Relaxed));
            let text = match (j.placing, open) {
                (false, _) => "Synthesizing with Yosys".into(),
                (true, 0) => format!("Placing, {:.0} s", j.start.elapsed().as_secs_f32()),
                (true, 1) => format!("Placed; looking for something better, {:.0} s", j.start.elapsed().as_secs_f32()),
                (true, o) => {
                    format!("Placing, {:.0} s: {runs} tries, closest has {} open", j.start.elapsed().as_secs_f32(), o - 1)
                }
            };
            ui.label(RichText::new(text).color(DIM));
            ui.ctx().request_repaint_after(Duration::from_millis(100));
        } else if let Some((text, _)) = &self.notice {
            ui.label(RichText::new(text).color(DIM));
        } else if self.stale {
            ui.label(RichText::new("Changed since the last build").color(REG));
        } else if let Some(s) = &self.session {
            let p = &s.placement;
            let stat = |ui: &mut Ui, n: String, what: &str, tip: &str| {
                ui.label(RichText::new(n).strong()).on_hover_text(tip);
                ui.label(RichText::new(what).color(DIM)).on_hover_text(tip);
                ui.add_space(6.0);
            };
            ui.label(RichText::new(&self.top).monospace().color(TEXT));
            ui.add_space(6.0);
            let tip = format!(
                "{} compute something, {} pass signals on. Found in {:.1} s",
                p.used() - p.relays(),
                p.relays(),
                p.seconds
            );
            stat(ui, format!("{}/{N}", p.used()), "CLBs", &tip);
            stat(
                ui,
                p.latency.to_string(),
                if p.latency == 1 { "clock late" } else { "clocks late" },
                "How much later the outputs show each value than the Verilog says",
            );
            let wires: Vec<String> =
                p.jumpers.iter().map(|j| format!("{} to ui_in[{}]", crate::fabric::pin_name(j.pin), j.ui)).collect();
            let tip = if wires.is_empty() { "None needed".into() } else { format!("Connect {}", wires.join(", ")) };
            stat(ui, p.jumpers.len().to_string(), if p.jumpers.len() == 1 { "jumper wire" } else { "jumper wires" }, &tip);
        }
    }

    fn source_tab(&mut self, ui: &mut Ui) {
        if self.files.len() > 1 {
            ui.horizontal_wrapped(|ui| {
                for (i, f) in self.files.iter().enumerate() {
                    let name = format!("{}{}", f.source.name(), if f.dirty() { " *" } else { "" });
                    if ui.selectable_label(self.file == i, name).clicked() {
                        self.file = i;
                    }
                }
            });
        }
        let room = if self.messages.is_empty() {
            0.0
        } else {
            (ui.available_height() * 0.38).min(24.0 + 40.0 * self.messages.len() as f32)
        };
        let size = vec2(ui.available_width(), ui.available_height() - room);
        let f = &mut self.files[self.file];
        let name = f.source.name();
        let marks: Vec<(usize, bool)> = self
            .messages
            .iter()
            .filter_map(|m| m.at.as_ref().filter(|a| a.0 == name).map(|a| (a.1, m.severity == Severity::Error)))
            .collect();
        let scroll = self.scroll_to.take();
        ui.allocate_ui(size, |ui| {
            if editor::show(ui, &mut f.source.text, &mut f.cache, &marks, scroll) {
                self.stale = true;
                self.notice = None;
            }
        });
        if self.messages.is_empty() {
            return;
        }
        egui::ScrollArea::vertical().auto_shrink(false).id_salt("messages").show(ui, |ui| {
            for m in &self.messages {
                let (color, kind) = match m.severity {
                    Severity::Error => (ERROR, "Error"),
                    Severity::Warning => (REG, "Warning"),
                    Severity::Info => (DIM, "Note"),
                };
                ui.horizontal_wrapped(|ui| {
                    ui.spacing_mut().item_spacing.x = 5.0;
                    ui.label(RichText::new(kind).color(color).strong());
                    if let Some((file, line)) = &m.at
                        && ui.link(RichText::new(format!("{file}:{line}")).monospace().color(DIM)).clicked()
                    {
                        self.file = self.files.iter().position(|f| f.source.name() == *file).unwrap_or(self.file);
                        self.scroll_to = Some(*line);
                    }
                    ui.label(&m.text);
                });
            }
        });
    }

    fn left_panel(&mut self, ui: &mut Ui) {
        // Keep the panel's width, however narrow the content
        ui.set_min_width(ui.available_width());
        ui.horizontal(|ui| {
            for (tab, name) in [(Tab::Source, "Source"), (Tab::Pins, "Pins"), (Tab::Settings, "Settings"), (Tab::Log, "Log")] {
                ui.selectable_value(&mut self.tab, tab, name);
            }
            let f = &self.files[self.file];
            if self.files.len() == 1 && self.tab == Tab::Source && ui.available_width() > 120.0 {
                ui.with_layout(Layout::right_to_left(Align::Center), |ui| {
                    ui.label(
                        RichText::new(format!("{}{}", f.source.name(), if f.dirty() { " *" } else { "" }))
                            .monospace()
                            .color(FAINT),
                    );
                });
            }
        });
        ui.add_space(2.0);
        match self.tab {
            Tab::Source => self.source_tab(ui),
            Tab::Pins => {
                self.stale |= panels::pins(ui, &self.ports, &mut self.settings, &mut self.free_pins, self.session.as_ref())
            }
            Tab::Settings => self.stale |= panels::settings(ui, &mut self.settings, &mut self.options),
            Tab::Log => {
                egui::ScrollArea::both().auto_shrink(false).stick_to_bottom(true).show(ui, |ui| {
                    ui.add(egui::Label::new(RichText::new(self.log.trim()).monospace().size(11.0).color(DIM)).extend());
                });
            }
        }
    }

    fn transport(&mut self, ui: &mut Ui) {
        ui.horizontal(|ui| {
            ui.add_enabled_ui(self.session.is_some(), |ui| {
                if ui.button("Reset").on_hover_text("Back to clock 0 (R)").clicked() {
                    self.reset();
                }
                let run = egui::Button::new(if self.running { "Pause" } else { "Run" }).min_size(vec2(58.0, 0.0));
                let run = if self.running { run } else { run.fill(mix(RAISED, LUT, 0.35)) };
                if ui.add(run).on_hover_text("Start or stop the clock (space)").clicked() {
                    self.running = !self.running;
                    self.cursor = None;
                }
                if ui.button("Step").on_hover_text("One clock (right arrow)").clicked() {
                    self.running = false;
                    self.step(1);
                }
                if ui.button("+16").on_hover_text("16 clocks").clicked() {
                    self.running = false;
                    self.step(16);
                }
            });
            ui.add_space(8.0);
            ui.label(RichText::new("Speed").color(DIM));
            ui.spacing_mut().slider_width = (ui.available_width() - 250.0).clamp(50.0, 130.0);
            ui.add(egui::Slider::new(&mut self.speed, 0.0..=6.5).show_value(false));
            ui.add_sized([86.0, 18.0], egui::Label::new(RichText::new(rate(10f64.powf(self.speed as f64))).monospace()));
            if let Some(s) = &self.session {
                ui.separator();
                match self.cursor {
                    Some(c) => {
                        ui.label(RichText::new(format!("Looking at clock {c}")).color(ACCENT));
                        if ui.button("Back to now").on_hover_text("Escape").clicked() {
                            self.cursor = None;
                        }
                    }
                    None => drop(ui.label(RichText::new(format!("Clock {}", s.clock)).monospace())),
                }
                if self.running
                    && self.measure.2 > 0.0
                    && self.measure.2 < 0.8 * 10f64.powf(self.speed as f64)
                    && self.speed > 3.0
                {
                    ui.label(RichText::new(format!("(running at {})", rate(self.measure.2))).color(DIM));
                }
            }
            ui.with_layout(Layout::right_to_left(Align::Center), |ui| {
                if self.waves.start.is_some() && ui.button("Follow").on_hover_text("Scroll along with the newest clock").clicked()
                {
                    self.waves.start = None;
                }
                // Only where it does not get in the way
                if ui.available_width() > 330.0 {
                    ui.label(RichText::new("Wheel to zoom, drag to look back, click to see that clock").small().color(FAINT));
                }
            });
        });
    }

    fn legend(&mut self, ui: &mut Ui) {
        ui.horizontal(|ui| {
            for (color, square, text, tip) in [
                (LUT, false, "LUT", "Round lamps, and wires left of a column: values within the same clock"),
                (REG, true, "Register", "Square lamps, and wires right of a column: values stored at the last clock"),
                (RELAY, true, "Passes a signal on", "CLBs that only carry a signal further along the chain"),
                (WIRE, false, "Jumper", "Wires outside the chip, from an output pin to an input pin"),
            ] {
                let (r, a) = ui.allocate_exact_size(vec2(10.0, 14.0), egui::Sense::hover());
                if square {
                    ui.painter().rect_filled(egui::Rect::from_center_size(r.center(), vec2(8.0, 8.0)), 1.5, color);
                } else {
                    ui.painter().circle_filled(r.center(), 4.5, color);
                }
                let b = ui.label(RichText::new(text).small().color(DIM));
                a.union(b).on_hover_text(tip);
                ui.add_space(5.0);
            }
            ui.with_layout(Layout::right_to_left(Align::Center), |ui| {
                ui.selectable_value(&mut self.view.wires, Wires::Selected, RichText::new("Selected").small());
                ui.selectable_value(&mut self.view.wires, Wires::All, RichText::new("All").small());
                ui.label(RichText::new("Wires").small().color(DIM));
            });
        });
    }

    /// What to show where the fabric cannot say it: a failed build or none yet.
    fn overlay(&self, ui: &Ui, area: egui::Rect) {
        let text = match (&self.session, &self.job) {
            (None, None) if self.messages.iter().any(|m| m.severity == Severity::Error) => {
                "The build failed. See the messages under the source"
            }
            (None, None) => "Press Build to see the design here",
            _ => return,
        };
        let g = ui.painter().layout_no_wrap(text.into(), sans(16.0), TEXT);
        let r = egui::Rect::from_center_size(area.center(), g.size() + vec2(36.0, 22.0));
        ui.painter().rect(r, 8.0, PANEL, egui::Stroke::new(1.0, LINE), egui::StrokeKind::Inside);
        ui.painter().galley(r.center() - g.size() * 0.5, g, TEXT);
    }
}

fn rate(hz: f64) -> String {
    match hz {
        x if x < 10.0 => format!("{x:.1} Hz"),
        x if x < 1e3 => format!("{x:.0} Hz"),
        x if x < 1e4 => format!("{:.1} kHz", x / 1e3),
        x if x < 1e6 => format!("{:.0} kHz", x / 1e3),
        x => format!("{:.1} MHz", x / 1e6),
    }
}

impl eframe::App for Studio {
    fn ui(&mut self, ui: &mut Ui, _frame: &mut eframe::Frame) {
        let ctx = ui.ctx().clone();
        self.listen();
        self.answered(&ctx);
        self.reload(&ctx);
        self.guard_changes(&ctx);
        if self.dialog.is_none() && self.pending.is_none() {
            self.shortcuts(ui);
        }
        self.advance(&ctx);
        if self.notice.as_ref().is_some_and(|n| n.1.elapsed() > Duration::from_secs(5)) {
            self.notice = None;
        }

        // Signals to show: those of the clock looked at, or the present ones
        let cursor = self.cursor;
        let values = self.session.as_ref().map(|s| cursor.and_then(|c| s.at(c)).unwrap_or_else(|| s.now()));
        let averaged = self.running && self.speed >= 1.6 && cursor.is_none();
        if let Some(v) = &values
            && !averaged
        {
            self.glow = Self::still(v);
        }

        let bar = egui::Frame::new().fill(PANEL).inner_margin(egui::Margin::symmetric(12, 4));
        Panel::top("top").exact_size(42.0).frame(bar).show(ui, |ui| self.top_bar(ui));
        let side = egui::Frame::new().fill(PANEL).inner_margin(egui::Margin::same(8));
        Panel::left("left")
            .default_size(470.0)
            .size_range(280.0..=(ctx.content_rect().width() - 890.0).max(280.0))
            .frame(side)
            .show(ui, |ui| self.left_panel(ui));
        Panel::right("right").default_size(270.0).size_range(240.0..=420.0).frame(side).show(ui, |ui| {
            egui::ScrollArea::vertical().auto_shrink(false).show(ui, |ui| {
                let (Some(s), Some(v)) = (&mut self.session, &values) else {
                    ui.label(RichText::new("Inputs and outputs appear here once the design is built").color(FAINT));
                    return;
                };
                panels::ports(ui, s, v, &self.glow, cursor.is_none(), &mut self.seven);
                ui.add_space(4.0);
                ui.separator();
                match self.selected {
                    Some(n) => panels::inspector(ui, s, v, n, &mut self.waves, &mut self.selected),
                    None => drop(ui.label(RichText::new("Click a CLB to look inside").color(DIM))),
                }
            });
        });
        Panel::bottom("bottom").default_size(210.0).size_range(90.0..=600.0).resizable(true).frame(side).show(ui, |ui| {
            self.transport(ui);
            match &self.session {
                Some(s) => waves::show(ui, &mut self.waves, s, &mut self.cursor),
                None => drop(ui.allocate_space(ui.available_size())),
            }
        });
        let middle = egui::Frame::new().fill(BG).inner_margin(egui::Margin::same(6));
        egui::CentralPanel::default().frame(middle).show(ui, |ui| {
            self.legend(ui);
            let area = ui.available_rect_before_wrap();
            let session = self.session.as_ref().zip(values.as_ref()).map(|(s, v)| (s, v, &self.glow));
            let clicked = canvas::show(ui, &mut self.view, session, self.selected);
            if let Some(s) = clicked.select {
                self.selected = s;
            }
            if let Some(i) = clicked.toggle
                && let Some(s) = &mut self.session
                && cursor.is_none()
            {
                s.ui ^= 1 << i;
            }
            self.overlay(ui, area);
        });
    }
}
