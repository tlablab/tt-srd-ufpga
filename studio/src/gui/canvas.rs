//! The fabric as it lies on the chip: 3 columns of 19 CLBs, pins along the top edge.

use super::theme::*;
use crate::fabric::*;
use crate::netlist::Tap;
use crate::place::{Placement, Use};
use crate::session::{Glow, Session};
use eframe::egui::{self, Align2, Color32, Painter, Pos2, Rect, Response, Sense, Shape, Stroke, StrokeKind, Vec2, pos2, vec2};

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Wires {
    All,
    Selected,
}

/// Zoom and position, and what is under the pointer.
pub struct View {
    pub zoom: f32,
    pub pan: Vec2,
    pub wires: Wires,
    /// CLB under the pointer, here or in another panel.
    pub hovered: Option<usize>,
}

impl Default for View {
    fn default() -> Self {
        Self { zoom: 1.0, pan: Vec2::ZERO, wires: Wires::All, hovered: None }
    }
}

/// Short name of what a CLB holds.
pub fn title(p: &Placement, u: &Use) -> String {
    let named = |age: usize| p.net.names.get(&Tap { age, ..u.tap }).cloned();
    if u.relay {
        return named(u.tap.age + 1).unwrap_or_else(|| {
            let base = p.net.name(Tap { age: if named(0).is_none() && named(1).is_some() { 1 } else { 0 }, ..u.tap });
            if u.tap.age == 0 { base } else { format!("{base} -{}", u.tap.age) }
        });
    }
    named(1).or_else(|| named(0)).unwrap_or_else(|| p.net.name(Tap { age: 0, ..u.tap }))
}

// Sizes at scale 1
const CLB_H: f32 = 23.0;
const ROW: f32 = 27.0;
const GROUP_GAP: f32 = 6.0;
const LEFT: f32 = 32.0;
const RIGHT: f32 = 36.0;
const MARGIN: f32 = 18.0;
const PINS_H: f32 = 82.0;

struct Layout {
    origin: Pos2,
    k: f32,
    clb_w: f32,
}

impl Layout {
    fn new(area: Rect, view: &View) -> Self {
        let height = PINS_H + Self::grid_height() + 2.0 * MARGIN;
        let fit = (area.height() / height).clamp(0.62, 1.7);
        let clb_w = ((area.width() / fit - 2.0 * MARGIN) / COLS as f32 - LEFT - RIGHT).clamp(120.0, 300.0);
        let k = fit * view.zoom;
        let size = vec2(Self::width(clb_w), height) * k;
        let spare = (area.size() - size) * 0.5;
        Self { origin: area.min + vec2(spare.x, spare.y.max(0.0)) + view.pan, k, clb_w }
    }

    fn width(clb_w: f32) -> f32 {
        2.0 * MARGIN + COLS as f32 * (LEFT + clb_w + RIGHT)
    }

    fn grid_height() -> f32 {
        // 5 group boundaries is the most in any column
        ROWS as f32 * ROW + 5.0 * GROUP_GAP
    }

    fn at(&self, x: f32, y: f32) -> Pos2 {
        self.origin + vec2(x, y) * self.k
    }

    fn die(&self) -> Rect {
        Rect::from_min_max(self.at(0.0, 0.0), self.at(Self::width(self.clb_w), PINS_H + Self::grid_height() + 2.0 * MARGIN))
    }

    fn clb(&self, n: usize) -> Rect {
        let (col, row) = (n / ROWS, n % ROWS);
        let first = col * ROWS;
        let gaps = n / GROUP - first / GROUP;
        let x = MARGIN + (COLS - 1 - col) as f32 * (LEFT + self.clb_w + RIGHT) + LEFT;
        let y = PINS_H + MARGIN + Self::grid_height() - (row + 1) as f32 * ROW - gaps as f32 * GROUP_GAP;
        Rect::from_min_size(self.at(x, y), vec2(self.clb_w, CLB_H) * self.k)
    }

    /// Input pins on the left, output pins on the right.
    fn pin(&self, input: bool, p: usize) -> Rect {
        let inner = Self::width(self.clb_w) - 2.0 * MARGIN;
        let gap = 16.0;
        let w = (inner - 2.0 * gap) / 24.0;
        let slot = if input { p } else { 8 + p };
        let x = MARGIN + slot as f32 * w + (slot / 8) as f32 * gap;
        Rect::from_min_size(self.at(x + 1.5, 16.0), vec2(w - 3.0, 54.0) * self.k)
    }
}

pub struct Clicked {
    pub toggle: Option<usize>,
    pub select: Option<Option<usize>>,
}

pub fn show(ui: &mut egui::Ui, view: &mut View, session: Option<(&Session, &Values, &Glow)>, selected: Option<usize>) -> Clicked {
    let mut clicked = Clicked { toggle: None, select: None };
    let (response, painter) = ui.allocate_painter(ui.available_size(), Sense::click_and_drag());
    let area = response.rect;
    painter.rect_filled(area, 0.0, BG);
    navigate(ui, &response, view, area);
    let l = Layout::new(area, view);
    let k = l.k;

    painter.rect(l.die(), 10.0 * k, mix(BG, PANEL, 0.75), Stroke::new(1.0, LINE), StrokeKind::Inside);

    let pointer = response.hover_pos();
    let over = pointer.and_then(|p| (0..N).find(|&n| l.clb(n).expand(1.5 * k).contains(p)));
    if pointer.is_some() {
        view.hovered = over;
    }
    let pin_over = pointer.and_then(|p| {
        let ins = (0..N_UI).map(|i| (true, i));
        ins.chain((0..N_PIN).map(|i| (false, i))).find(|&(i, n)| l.pin(i, n).contains(p))
    });

    let Some((s, values, glow)) = session else {
        (0..N).for_each(|n| unused(&painter, &l, n, false));
        for p in 0..N_UI {
            pin(&painter, &l, true, p, None, 0.0, false);
        }
        for p in 0..N_PIN {
            pin(&painter, &l, false, p, None, 0.0, false);
        }
        return clicked;
    };
    let p = &s.placement;

    // What to emphasize: the selected or hovered CLB with its neighbors, or all users of a pin
    let focus = view.hovered.or(selected);
    let uses_pin = |n: usize| match pin_over {
        Some((true, i)) => inputs(p, n).any(|(_, src)| src == Source::Ui(i)),
        Some((false, i)) => pin_clb(i) == n,
        None => false,
    };

    for n in 0..N {
        for (j, src) in inputs(p, n) {
            let (m, comb) = match src {
                Source::Out(m) => (m, !p.bits.0[m].ff),
                Source::Q(m) => (m, false),
                Source::Ui(_) => continue,
            };
            let near = focus == Some(n) || focus == Some(m);
            let strength = match (view.wires, focus.is_some()) {
                (_, true) if near => 1.0,
                (Wires::Selected, _) => continue,
                (_, true) => 0.25,
                (_, false) => 0.8,
            };
            let on = if comb { glow.lut[m] } else { glow.q[m] };
            wire(&painter, &l, m, n, j, comb, on, strength, near);
        }
    }

    for n in 0..N {
        match &p.uses[n] {
            Some(u) => {
                let look = Look { selected: selected == Some(n), hovered: view.hovered == Some(n), marked: uses_pin(n) };
                clb(&painter, &l, s, n, u, values, glow, look);
            }
            None => unused(&painter, &l, n, selected == Some(n)),
        }
    }

    for j in &p.jumpers {
        jumper(&painter, &l, j, glow.pins[j.pin]);
    }
    for i in 0..N_UI {
        let label = match p.jumpers.iter().find(|j| j.ui == i) {
            Some(j) => Some(Label::Wire("from", short_pin(j.pin))),
            None => p.input_pins.iter().position(|&x| x == i).map(|x| Label::Port(&p.net.inputs[x].name)),
        };
        let hover = pin_over == Some((true, i)) && matches!(label, Some(Label::Port(_)));
        pin(&painter, &l, true, i, label, (values.ui >> i & 1) as f32, hover);
    }
    for i in 0..N_PIN {
        let port = p.output_pins.iter().position(|&x| x == i).map(|x| Label::Port(&p.net.outputs[x].name));
        let label = port.or_else(|| p.jumpers.iter().find(|j| j.pin == i).map(|j| Label::Wire("to", format!("ui{}", j.ui))));
        pin(&painter, &l, false, i, label, glow.pins[i], pin_over == Some((false, i)));
    }

    if response.clicked() {
        match pin_over {
            Some((true, i)) => clicked.toggle = p.input_pins.contains(&i).then_some(i),
            Some((false, i)) => clicked.select = Some(Some(pin_clb(i))),
            None => clicked.select = Some(over),
        }
    }
    let hint = match (pin_over, over) {
        (Some((true, i)), _) => Some(match p.input_pins.iter().position(|&x| x == i) {
            Some(x) => format!("ui_in[{i}]: {}\nClick to change it", p.net.inputs[x].name),
            None if p.jumpers.iter().any(|j| j.ui == i) => format!("ui_in[{i}]: wired to an output pin outside the chip"),
            None => format!("ui_in[{i}]: not used"),
        }),
        (Some((false, i)), _) => Some(match p.output_pins.iter().position(|&x| x == i) {
            Some(x) => format!("{}: {}\nDriven by CLB {}", pin_name(i), p.net.outputs[x].name, pin_clb(i)),
            None => format!("{}: not used, shows CLB {}", pin_name(i), pin_clb(i)),
        }),
        (_, Some(n)) => p.uses[n].as_ref().map(|u| format!("CLB {n}: {}", describe(p, u))),
        _ => None,
    };
    if let Some(text) = hint {
        response.on_hover_text_at_pointer(text);
    }
    clicked
}

/// What a CLB does, in words.
pub fn describe(p: &Placement, u: &Use) -> String {
    let name = title(p, u);
    let what = if u.relay { format!("passes {name} on") } else { format!("computes {name}") };
    match u.tap.age {
        0 => what,
        _ if u.relay => what,
        1 => format!("{what}, one clock late"),
        a => format!("{what}, {a} clocks late"),
    }
}

/// Every LUT input in use and its source.
pub fn inputs(p: &Placement, n: usize) -> impl Iterator<Item = (usize, Source)> + '_ {
    let c = p.bits.0[n];
    p.uses[n].iter().flat_map(move |u| u.inputs.iter().map(move |&(j, _)| (j, source(n, j, c.sel[j]))))
}

pub fn short_pin(p: usize) -> String {
    if p < 8 { format!("uo{p}") } else { format!("uio{}", p - 8) }
}

fn navigate(ui: &egui::Ui, response: &Response, view: &mut View, area: Rect) {
    if response.dragged() {
        view.pan += response.drag_delta();
    }
    if let Some(at) = response.hover_pos() {
        let (scroll, pinch) = ui.input(|i| (i.smooth_scroll_delta().y, i.zoom_delta()));
        let by = pinch * (scroll * 0.0025).exp();
        if by != 1.0 {
            let old = view.zoom;
            view.zoom = (old * by).clamp(0.6, 5.0);
            // Keep the point under the pointer where it is; the grid is centered in the area at zoom 1
            let from = at - area.center() - view.pan;
            view.pan -= from * (view.zoom / old - 1.0);
            if view.zoom <= 1.0 {
                view.pan *= 0.8;
            }
        }
    }
    if response.double_clicked() {
        *view = View { wires: view.wires, hovered: view.hovered, ..View::default() };
    }
}

fn unused(painter: &Painter, l: &Layout, n: usize, selected: bool) {
    let r = l.clb(n);
    let line = if selected { DIM } else { mix(BG, LINE, 0.55) };
    painter.rect_stroke(r, 3.0 * l.k, Stroke::new(1.0, line), StrokeKind::Inside);
    painter.text(pos2(r.min.x + 5.0 * l.k, r.center().y), Align2::LEFT_CENTER, n, mono(8.5 * l.k), mix(BG, FAINT, 0.6));
}

struct Look {
    selected: bool,
    hovered: bool,
    marked: bool,
}

#[allow(clippy::too_many_arguments)]
fn clb(painter: &Painter, l: &Layout, s: &Session, n: usize, u: &Use, v: &Values, glow: &Glow, look: Look) {
    let (k, r, p) = (l.k, l.clb(n), &s.placement);
    let q = glow.q[n];
    let base = if u.relay { mix(RAISED, RELAY, 0.05) } else { RAISED };
    let mut fill = mix(base, REG, 0.17 * q);
    if look.hovered {
        fill = mix(fill, TEXT, 0.08);
    }
    let edge = match look {
        Look { selected: true, .. } => Stroke::new(1.8, TEXT),
        Look { marked: true, .. } => Stroke::new(1.8, ACCENT),
        _ => Stroke::new(1.0, if u.relay { mix(LINE, RELAY, 0.4) } else { mix(LINE, TEXT, 0.18) }),
    };
    painter.rect(r, 3.0 * k, fill, edge, StrokeKind::Inside);
    let y = r.center().y;
    painter.text(pos2(r.min.x + 5.0 * k, y), Align2::LEFT_CENTER, n, mono(8.5 * k), FAINT);

    // Lamps: the LUT's output is round, the register square
    let mut x = r.max.x - 10.0 * k;
    let sq = Rect::from_center_size(pos2(x, y), Vec2::splat(8.5 * k));
    painter.rect(sq, 1.5 * k, mix(OFF, REG, q), Stroke::new(1.0, mix(LINE, REG, 0.35 + 0.65 * q)), StrokeKind::Outside);
    x -= 14.0 * k;
    let lut = glow.lut[n];
    painter.circle(pos2(x, y), 4.6 * k, mix(OFF, LUT, lut), Stroke::new(1.0, mix(LINE, LUT, 0.35 + 0.65 * lut)));
    x -= 9.0 * k;

    // Pins this CLB drives and reads
    let tag = |x: &mut f32, text: String, color: Color32| {
        let g = painter.layout_no_wrap(text, mono(8.5 * k), color);
        let w = g.size().x + 6.0 * k;
        let t = Rect::from_min_max(pos2(*x - w, y - 6.0 * k), pos2(*x, y + 6.0 * k));
        painter.rect(t, 2.0 * k, mix(fill, color, 0.10), Stroke::new(0.8, mix(LINE, color, 0.35)), StrokeKind::Inside);
        painter.galley(t.center() - g.size() * 0.5, g, color);
        *x -= w + 3.0 * k;
    };
    for pin in 0..N_PIN {
        let shown = p.output_pins.contains(&pin) || p.jumpers.iter().any(|j| j.pin == pin);
        if shown && pin_clb(pin) == n {
            tag(&mut x, short_pin(pin), mix(DIM, TEXT, glow.pins[pin]));
        }
    }
    let name_x = r.min.x + 21.0 * k;
    let name = title(p, u);
    let color = if u.relay { mix(RELAY, TEXT, 0.25) } else { TEXT };
    let mut font = 11.0 * k;
    let mut g = painter.layout_no_wrap(name.clone(), mono(font), color);
    let ui_pins: Vec<usize> = inputs(p, n).filter_map(|(_, s)| if let Source::Ui(i) = s { Some(i) } else { None }).collect();
    for i in ui_pins {
        // Leave the name some room
        if x - 24.0 * k > name_x + g.size().x {
            tag(&mut x, format!("ui{i}"), mix(FAINT, TEXT, (v.ui >> i & 1) as f32));
        }
    }
    if name_x + g.size().x > x {
        font *= ((x - name_x) / g.size().x).max(0.72);
        g = painter.layout_no_wrap(name, mono(font), color);
    }
    let clip = Rect::from_min_max(pos2(name_x, r.min.y), pos2(x, r.max.y));
    painter.with_clip_rect(painter.clip_rect().intersect(clip)).galley(pos2(name_x, y - g.size().y * 0.5), g, color);
}

/// A wire between CLBs: same clock on the left of a column, registered on the right, one lane per distance.
#[allow(clippy::too_many_arguments)]
fn wire(painter: &Painter, l: &Layout, from: usize, to: usize, j: usize, comb: bool, on: f32, strength: f32, thick: bool) {
    let k = l.k;
    let (a, b) = (l.clb(from), l.clb(to));
    let color = if comb { LUT } else { REG };
    let color = mix(mix(LINE, color, 0.22), color, on).gamma_multiply(strength);
    let stroke = Stroke::new((if thick { 1.9 } else { 1.2 }) * k.max(0.8), color);
    let ya = a.center().y;
    let yb = b.center().y + (j as f32 - 1.5) * 4.0 * k;
    let d = (to + N - from) % N;
    let same = from / ROWS == to / ROWS && from <= to;
    let points = if same {
        let (side, xa, xb) = if comb { (-1.0, a.min.x, b.min.x) } else { (1.0, a.max.x, b.max.x) };
        if d == 0 {
            // The CLB's own register
            let x = xa + 6.0 * k;
            vec![pos2(xa, ya + 3.0 * k), pos2(x, ya + 3.0 * k), pos2(x, yb), pos2(xb, yb)]
        } else {
            let x = xa + side * (7.0 + 5.0 * d as f32) * k;
            vec![pos2(xa, ya), pos2(x, ya), pos2(x, yb), pos2(xb, yb)]
        }
    } else if from < to {
        // To the bottom of the next column, through the channel in between
        let x = b.max.x + (11.0 + 5.0 * d as f32) * k + 6.0 * k;
        vec![pos2(a.min.x, ya), pos2(x, ya), pos2(x, yb), pos2(b.max.x, yb)]
    } else {
        // Once round the chain: over the top and down the right side
        let top = l.at(0.0, PINS_H + 2.0 + 3.0 * j as f32).y;
        let (x1, x2) = (a.min.x - (8.0 + 4.0 * d as f32) * k, b.max.x + (28.0 + 2.0 * d as f32) * k);
        vec![pos2(a.min.x, ya), pos2(x1, ya), pos2(x1, top), pos2(x2, top), pos2(x2, yb), pos2(b.max.x, yb)]
    };
    let end = *points.last().unwrap();
    painter.add(Shape::line(rounded(&points, 3.5 * k), stroke));
    painter.circle_filled(end, 1.7 * k, color);
}

/// Take the corners off a path.
fn rounded(points: &[Pos2], r: f32) -> Vec<Pos2> {
    let mut out = vec![points[0]];
    for w in points.windows(3) {
        let (a, b, c) = (w[0], w[1], w[2]);
        let r = r.min((b - a).length() * 0.5).min((c - b).length() * 0.5);
        let (p, q) = (b + (a - b).normalized() * r, b + (c - b).normalized() * r);
        for i in 0..=4 {
            let t = i as f32 / 4.0;
            out.push(p.lerp(b, t).lerp(b.lerp(q, t), t));
        }
    }
    out.push(points[points.len() - 1]);
    out
}

/// What a pin is used for.
enum Label<'a> {
    Port(&'a str),
    /// A jumper, `from` or `to` another pin.
    Wire(&'static str, String),
}

fn pin(painter: &Painter, l: &Layout, input: bool, p: usize, label: Option<Label>, on: f32, hover: bool) {
    let (k, r) = (l.k, l.pin(input, p));
    let used = label.is_some();
    let on = if used { on } else { 0.0 };
    let fill = if used { mix(RAISED, TEXT, 0.10 * on + if hover { 0.08 } else { 0.0 }) } else { mix(BG, RAISED, 0.4) };
    let edge = if used { mix(LINE, TEXT, 0.15 + 0.5 * on) } else { mix(BG, LINE, 0.6) };
    painter.rect(r, 4.0 * k, fill, Stroke::new(1.0, edge), StrokeKind::Inside);
    let pin_name = if input { format!("ui{p}") } else { short_pin(p) };
    let color = if used { DIM } else { mix(BG, FAINT, 0.7) };
    painter.text(pos2(r.center().x, r.min.y + 8.0 * k), Align2::CENTER_CENTER, pin_name, mono(8.0 * k), color);
    let lamp = pos2(r.center().x, r.min.y + 21.0 * k);
    let light = if input { ACCENT } else { TEXT };
    if input {
        // A small switch
        let w = Rect::from_center_size(lamp, vec2(17.0, 9.0) * k);
        painter.rect(w, 4.5 * k, mix(OFF, light, on * 0.9), Stroke::new(1.0, edge), StrokeKind::Inside);
        let x = w.min.x + 4.5 * k + on * 8.0 * k;
        painter.circle_filled(pos2(x, lamp.y), 3.1 * k, if used { TEXT } else { FAINT });
    } else {
        if on > 0.0 {
            painter.circle_filled(lamp, 8.0 * k, light.gamma_multiply(0.16 * on));
        }
        painter.circle(lamp, 4.8 * k, mix(OFF, light, on), Stroke::new(1.0, edge));
    }
    if let Some(label) = label {
        // The bit number gets its own line, so that it stays readable under a long name
        let (base, bit, color) = match &label {
            Label::Port(name) => {
                let (base, bit) = name.split_at(name.find('[').unwrap_or(name.len()));
                (base, bit, mix(DIM, TEXT, on))
            }
            Label::Wire(way, pin) => (*way, pin.as_str(), mix(mix(DIM, WIRE, 0.6), WIRE, on)),
        };
        let line = |text: &str, y: f32| {
            let size = 8.5 * k;
            let room = r.width() - 2.0 * k;
            let mut text = text.to_string();
            let mut g = painter.layout_no_wrap(text.clone(), mono(size), color);
            while g.size().x > room && text.chars().count() > 2 {
                text.truncate(text.trim_end_matches('…').char_indices().next_back().map_or(0, |c| c.0));
                text.push('…');
                g = painter.layout_no_wrap(text.clone(), mono(size), color);
            }
            painter.galley(pos2(r.center().x, r.min.y + y * k) - g.size() * 0.5, g, color);
        };
        line(base, if bit.is_empty() { 40.0 } else { 36.0 });
        line(bit, 47.0);
    }
}

/// A wire outside the chip.
fn jumper(painter: &Painter, l: &Layout, j: &Jumper, on: f32) {
    let k = l.k;
    let (a, b) = (l.pin(false, j.pin).center_top(), l.pin(true, j.ui).center_top());
    let top = l.at(0.0, 5.0).y - 2.2 * j.ui as f32 * k * 0.4;
    let points = [a, pos2(a.x, top), pos2(b.x, top), b];
    let stroke = Stroke::new(1.8 * k.max(0.8), mix(mix(LINE, WIRE, 0.5), WIRE, on));
    painter.add(Shape::line(rounded(&points, 5.0 * k), stroke));
    painter.circle_filled(b, 2.2 * k, stroke.color);
    painter.circle_filled(a, 2.2 * k, stroke.color);
}
