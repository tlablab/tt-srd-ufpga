//! The panels around the fabric: inputs and outputs, the selected CLB, pin choices and settings.

use super::canvas::{describe, inputs, short_pin, title};
use super::theme::*;
use super::waves::{Probe, Waves};
use crate::fabric::*;
use crate::netlist::Tap;
use crate::place::Options;
use crate::session::{Glow, Session};
use crate::synth::{PortBit, Settings, find_yosys};
use eframe::egui::{
    self, Align2, Color32, ComboBox, DragValue, Grid, Rect, RichText, Sense, Slider, Stroke, StrokeKind, Ui, pos2, vec2,
};

pub fn heading(ui: &mut Ui, text: &str) {
    ui.add_space(4.0);
    ui.label(RichText::new(text.to_uppercase()).size(10.5).color(FAINT).strong());
}

/// One bit of a bus that can be clicked.
fn bit_button(ui: &mut Ui, on: bool, enabled: bool) -> bool {
    let (r, response) = ui.allocate_exact_size(vec2(19.0, 21.0), if enabled { Sense::click() } else { Sense::hover() });
    let fill = if on { ACCENT } else { RAISED };
    let edge = if response.hovered() && enabled { DIM } else { LINE };
    ui.painter().rect(r, 3.0, fill, Stroke::new(1.0, edge), StrokeKind::Inside);
    ui.painter().text(r.center(), Align2::CENTER_CENTER, on as u8, mono(12.0), if on { Color32::WHITE } else { DIM });
    response.clicked()
}

fn lamp(ui: &mut Ui, on: f32, size: f32) {
    let (r, _) = ui.allocate_exact_size(vec2(size + 6.0, size + 6.0), Sense::hover());
    if on > 0.0 {
        ui.painter().circle_filled(r.center(), size * 0.8, REG.gamma_multiply(0.18 * on));
    }
    ui.painter().circle(r.center(), size * 0.5, mix(OFF, REG, on), Stroke::new(1.0, mix(LINE, REG, 0.7 * on)));
}

/// Input switches and output lamps.
pub fn ports(ui: &mut Ui, s: &mut Session, v: &Values, glow: &Glow, live: bool, seven: &mut bool) {
    if s.ports.iter().any(|p| p.is_input) {
        heading(ui, "Inputs");
    }
    for i in 0..s.ports.len() {
        if !s.ports[i].is_input {
            continue;
        }
        let mut value = Session::port_value(&s.ports[i], v);
        let old = value;
        let bits = s.ports[i].pins.len();
        ui.horizontal(|ui| {
            ui.add_enabled_ui(live, |ui| {
                ui.label(RichText::new(&s.ports[i].name).monospace());
                ui.with_layout(egui::Layout::right_to_left(egui::Align::Center), |ui| {
                    if bits > 1 {
                        ui.add(DragValue::new(&mut value).range(0..=(1u32 << bits) - 1).speed(0.3));
                    }
                    ui.spacing_mut().item_spacing.x = 2.0;
                    for b in 0..bits {
                        if bit_button(ui, value >> b & 1 == 1, live && s.ports[i].pins[b].is_some()) {
                            value ^= 1 << b;
                        }
                    }
                });
            });
        });
        if value != old {
            s.set_port(i, value);
        }
    }
    heading(ui, "Outputs");
    for p in s.ports.iter().filter(|p| !p.is_input) {
        ui.horizontal(|ui| {
            ui.label(RichText::new(&p.name).monospace());
            ui.with_layout(egui::Layout::right_to_left(egui::Align::Center), |ui| {
                if p.pins.len() > 1 {
                    let x = Session::port_value(p, v);
                    let text = format!("{x:0w$X}", w = p.pins.len().div_ceil(4));
                    ui.label(RichText::new(text).monospace().color(DIM)).on_hover_text(format!("{x} in decimal"));
                }
                ui.spacing_mut().item_spacing.x = 1.0;
                for pin in &p.pins {
                    lamp(ui, pin.map_or(0.0, |p| glow.pins[p]), 9.0);
                }
            });
        });
    }
    ui.checkbox(seven, "7-segment digit on uo_out")
        .on_hover_text("As on the Tiny Tapeout demo board: uo_out[0] to [6] are segments a to g, uo_out[7] the dot");
    if *seven {
        seven_segments(ui, &glow.pins);
    }
}

fn seven_segments(ui: &mut Ui, pins: &[f32; 16]) {
    let (area, _) = ui.allocate_exact_size(vec2(ui.available_width(), 104.0), Sense::hover());
    let p = ui.painter();
    p.rect_filled(area, 6.0, BG);
    let c = area.center() - vec2(6.0, 0.0);
    let (w, h, t) = (42.0, 40.0, 8.0);
    let color = |i: usize| mix(Color32::from_rgb(38, 26, 26), Color32::from_rgb(255, 84, 72), pins[i]);
    // Segments a to g as (x, y, horizontal), in half heights from the middle
    let at = [
        (0.0, -1.0, true),
        (0.5, -0.5, false),
        (0.5, 0.5, false),
        (0.0, 1.0, true),
        (-0.5, 0.5, false),
        (-0.5, -0.5, false),
        (0.0, 0.0, true),
    ];
    for (i, (x, y, flat)) in at.into_iter().enumerate() {
        let size = if flat { vec2(w - t - 2.0, t) } else { vec2(t, h - t - 2.0) };
        p.rect_filled(Rect::from_center_size(c + vec2(x * w, y * h), size), 3.0, color(i));
    }
    p.circle_filled(c + vec2(w * 0.5 + 14.0, h), 4.5, color(7));
}

/// Everything about one CLB.
pub fn inspector(ui: &mut Ui, s: &Session, v: &Values, n: usize, waves: &mut Waves, select: &mut Option<usize>) {
    let p = &s.placement;
    let c = &p.bits.0[n];
    ui.horizontal(|ui| {
        ui.label(RichText::new(format!("CLB {n}")).heading());
        ui.label(RichText::new(format!("column {}, row {}", n / ROWS, n % ROWS)).small().color(FAINT));
    });
    let Some(u) = &p.uses[n] else {
        ui.label(RichText::new("Not used").color(DIM));
        return;
    };
    let color = if u.relay { RELAY } else { TEXT };
    let mut about = describe(p, u);
    about[..1].make_ascii_uppercase();
    ui.label(RichText::new(about).color(color));

    heading(ui, "LUT inputs");
    Grid::new("lut inputs").num_columns(3).spacing([10.0, 4.0]).show(ui, |ui| {
        for (j, src) in inputs(p, n) {
            let on = v.idx[n] >> j & 1 == 1;
            ui.label(RichText::new(format!("in{j}")).monospace().color(FAINT));
            ui.label(RichText::new(digit(on)).monospace().color(if on { TEXT } else { FAINT }));
            let mut link = |ui: &mut Ui, m: usize, how: &str, color: Color32| {
                let name = p.uses[m].as_ref().map(|u| title(p, u)).unwrap_or_default();
                let text = if m == n { "its own register".to_string() } else { format!("CLB {m} {how}: {name}") };
                if ui.link(RichText::new(text).color(color)).clicked() {
                    *select = Some(m);
                }
            };
            match src {
                Source::Ui(i) => {
                    let what = match p.jumpers.iter().find(|w| w.ui == i) {
                        Some(w) => format!("ui{i}, wired to {}", short_pin(w.pin)),
                        None => {
                            let name = p.input_pins.iter().position(|&x| x == i).map(|x| p.net.inputs[x].name.clone());
                            format!("ui{i}: {}", name.unwrap_or_default())
                        }
                    };
                    ui.label(RichText::new(what).color(ACCENT));
                }
                Source::Out(m) if !p.bits.0[m].ff => link(ui, m, "LUT", LUT),
                Source::Out(m) | Source::Q(m) => link(ui, m, "register", REG),
            }
            ui.end_row();
        }
    });
    if u.inputs.is_empty() {
        ui.label(RichText::new("None: a constant").color(DIM));
    }

    heading(ui, "Truth table");
    truth_table(ui, c, v.idx[n]);

    heading(ui, "Values");
    let mut value = |ui: &mut Ui, what: &str, on: bool, color: Color32, probe: Probe| {
        ui.horizontal(|ui| {
            ui.label(RichText::new(digit(on)).monospace().color(if on { color } else { DIM }));
            ui.label(what);
            ui.with_layout(egui::Layout::right_to_left(egui::Align::Center), |ui| {
                let have = waves.probes.contains(&probe);
                if ui.small_button(if have { "Remove wave" } else { "Add wave" }).clicked() {
                    if have { waves.probes.retain(|x| *x != probe) } else { waves.probes.push(probe) }
                }
            });
        });
    };
    let on_pin = (0..N_PIN).filter(|&x| pin_clb(x) == n && (p.output_pins.contains(&x) || p.jumpers.iter().any(|j| j.pin == x)));
    let pins: Vec<String> = on_pin.map(short_pin).collect();
    value(ui, "LUT", v.lut[n] != u.inverted, LUT, Probe::Lut(n));
    value(ui, "Register", s.register(n, v), REG, Probe::Register(n));
    if u.inverted {
        ui.label(RichText::new("Stored inverted, because it starts at 1").small().color(DIM));
    }
    if !pins.is_empty() {
        ui.label(format!("{} shows the {}", pins.join(", "), if c.ff { "register" } else { "LUT" }));
    }

    heading(ui, "Configuration");
    let words: Vec<String> = c.words().iter().map(|(w, d)| format!("{:02X} {d:02X}", address(n, *w))).collect();
    let sel: String = c.sel.iter().rev().map(|s| s.to_string()).collect();
    ui.label(RichText::new(format!("lut {:04X}  sources {sel}  ff {}", c.lut, c.ff as u8)).monospace());
    ui.label(RichText::new(format!("writes {}", words.join(", "))).monospace())
        .on_hover_text("uio_in and ui_in of each write, in hex");
    if u.tap.age > 0 && !u.relay {
        ui.label(RichText::new(format!("Design signal: {}", p.net.name(Tap { age: 1, ..u.tap }))).small().color(DIM));
    }
}

fn digit(on: bool) -> &'static str {
    if on { "1" } else { "0" }
}

/// The 16 entries as a map, `in3 in2` down and `in1 in0` across, with the current one marked.
fn truth_table(ui: &mut Ui, c: &Clb, now: u8) {
    let (cw, ch) = (30.0, 19.0);
    let (area, _) = ui.allocate_exact_size(vec2(cw * 5.0, ch * 5.0), Sense::hover());
    let p = ui.painter();
    let label = |i: usize| ["00", "01", "10", "11"][i];
    for i in 0..4 {
        p.text(area.min + vec2((i as f32 + 1.5) * cw, ch * 0.5), Align2::CENTER_CENTER, label(i), mono(9.5), FAINT);
        p.text(area.min + vec2(cw * 0.5, (i as f32 + 1.5) * ch), Align2::CENTER_CENTER, label(i), mono(9.5), FAINT);
        for j in 0..4 {
            let idx = 4 * i + j;
            let on = c.lut >> idx & 1 == 1;
            let r = Rect::from_min_size(area.min + vec2((j + 1) as f32 * cw, (i + 1) as f32 * ch), vec2(cw, ch)).shrink(1.0);
            let edge = if idx == now as usize { Stroke::new(1.6, TEXT) } else { Stroke::new(1.0, LINE) };
            p.rect(r, 2.0, if on { LUT.gamma_multiply(0.30) } else { BG }, edge, StrokeKind::Inside);
            p.text(r.center(), Align2::CENTER_CENTER, on as u8, mono(11.0), if on { LUT } else { FAINT });
        }
    }
    p.text(pos2(area.min.x + 1.0, area.min.y + ch * 0.5), Align2::LEFT_CENTER, "in", mono(9.5), FAINT);
}

/// Choice of pins; true if something changed.
pub fn pins(ui: &mut Ui, ports: &[PortBit], settings: &mut Settings, free: &mut bool, session: Option<&Session>) -> bool {
    let mut changed = false;
    ui.label(
        RichText::new(
            "Automatic pins fit best: each LUT input reaches only two of the input pins, and each output pin belongs to one CLB.",
        )
        .color(DIM),
    );
    changed |= ui
        .checkbox(free, "Ignore pins named in the source")
        .on_hover_text("Also moves ports called ui_in, uo_out and uio_out")
        .changed();
    if ports.is_empty() {
        ui.add_space(8.0);
        ui.label(RichText::new("Build the design to see its ports.").color(DIM));
        return changed;
    }
    egui::ScrollArea::vertical().auto_shrink(false).show(ui, |ui| {
        for is_input in [true, false] {
            let some: Vec<&PortBit> = ports.iter().filter(|p| p.is_input == is_input).collect();
            if some.is_empty() {
                continue;
            }
            heading(ui, if is_input { "Inputs" } else { "Outputs" });
            Grid::new(("pins", is_input)).num_columns(3).striped(true).spacing([14.0, 5.0]).show(ui, |ui| {
                for bit in some {
                    ui.label(RichText::new(&bit.name).monospace());
                    let name = |p: usize| if is_input { format!("ui_in[{p}]") } else { pin_name(p) };
                    let now = settings.pins.get(&bit.name).copied();
                    let text = now.map_or("Automatic".into(), name);
                    ComboBox::from_id_salt(&bit.name).selected_text(text).width(104.0).show_ui(ui, |ui| {
                        let mut pick = now;
                        ui.selectable_value(&mut pick, None, "Automatic");
                        (0..if is_input { N_UI } else { N_PIN }).for_each(|p| drop(ui.selectable_value(&mut pick, Some(p), name(p))));
                        if pick != now {
                            changed = true;
                            match pick {
                                Some(p) => drop(settings.pins.insert(bit.name.clone(), p)),
                                None => drop(settings.pins.remove(&bit.name)),
                            }
                        }
                    });
                    let port = bit.name.split('[').next().unwrap().to_string();
                    if is_input && (!bit.name.contains('[') || bit.name.ends_with("[0]")) {
                        let mut on = settings.static_ports.contains(&port) || bit.is_static;
                        let tip = "The design may use an old value of this port for a few clocks after it changes. That makes placement much easier for settings such as a PWM duty";
                        if ui.add_enabled(!bit.is_static || settings.static_ports.contains(&port), egui::Checkbox::new(&mut on, "rarely changes")).on_hover_text(tip).changed() {
                            changed = true;
                            if on { settings.static_ports.insert(port); } else { settings.static_ports.remove(&port); }
                        }
                    } else {
                        let at = session.and_then(|s| {
                            let net = &s.placement.net;
                            let x = net.outputs.iter().position(|o| o.name == bit.name)?;
                            (!is_input && now.is_none()).then(|| short_pin(s.placement.output_pins[x]))
                        });
                        ui.label(RichText::new(at.unwrap_or_default()).monospace().color(FAINT));
                    }
                    ui.end_row();
                }
            });
        }
    });
    changed
}

pub fn settings(ui: &mut Ui, settings: &mut Settings, options: &mut Options) -> bool {
    let old = (settings.clone(), *options);
    heading(ui, "Synthesis");
    ui.horizontal(|ui| {
        ui.label("Top module");
        let mut top = settings.top.clone().unwrap_or_default();
        ui.add(egui::TextEdit::singleline(&mut top).hint_text("automatic").desired_width(170.0));
        settings.top = (!top.trim().is_empty()).then(|| top.trim().into());
    });
    match find_yosys() {
        Some(p) => ui.label(RichText::new(format!("Yosys: {}", p.display())).color(DIM)),
        None => ui.label(
            RichText::new("Yosys was not found. Install it with `sudo apt install yosys`, or set UFPGA_YOSYS.").color(ERROR),
        ),
    };
    heading(ui, "Placement");
    let mut slider = |value: &mut usize, max: usize, text: &str, tip: &str| {
        ui.add(Slider::new(value, 0..=max).text(text)).on_hover_text(tip);
    };
    slider(
        &mut options.max_latency,
        40,
        "clocks of latency at most",
        "Signals only cross from one group of four CLBs to the next through a register. Letting all outputs come some clocks late gives them time to travel",
    );
    slider(
        &mut options.max_jumpers,
        8,
        "jumper wires at most",
        "Signals only run forward along the chain of CLBs. A wire outside the chip, from an output pin to a free input pin, brings one back",
    );
    ui.add(Slider::new(&mut options.seconds, 2.0..=300.0).logarithmic(true).fixed_decimals(0).text("seconds of search at most"));
    if ui.button("Defaults").clicked() {
        *options = Options::default();
    }
    old != (settings.clone(), *options)
}
