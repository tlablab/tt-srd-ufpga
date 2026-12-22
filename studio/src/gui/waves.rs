//! Waveforms of the ports and of any CLB, clock by clock.

use super::canvas::title;
use super::theme::*;
use crate::fabric::{N, Values};
use crate::session::Session;
use eframe::egui::{self, Align2, Pos2, Rect, Sense, Shape, Stroke, StrokeKind, Ui, pos2, vec2};

/// A CLB's signal added by the user.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Probe {
    Lut(usize),
    Register(usize),
}

pub struct Waves {
    /// Width of one clock.
    pub width: f32,
    /// First clock shown; follows the present if `None`.
    pub start: Option<f64>,
    pub probes: Vec<Probe>,
}

impl Default for Waves {
    fn default() -> Self {
        Self { width: 22.0, start: None, probes: vec![] }
    }
}

enum Row {
    Port(usize),
    Probe(Probe),
}

const NAMES: f32 = 150.0;
const ROW: f32 = 21.0;
const RULER: f32 = 18.0;

/// Draw the waves. Clicking picks the clock that the whole window shows; `cursor` is that clock.
pub fn show(ui: &mut Ui, w: &mut Waves, s: &Session, cursor: &mut Option<u64>) {
    let rows: Vec<Row> = (0..s.ports.len()).map(Row::Port).chain(w.probes.iter().map(|&p| Row::Probe(p))).collect();
    egui::ScrollArea::vertical().auto_shrink(false).show(ui, |ui| {
        let size = vec2(ui.available_width(), (RULER + rows.len() as f32 * ROW + 4.0).max(ui.available_height()));
        let (response, painter) = ui.allocate_painter(size, Sense::click_and_drag());
        let area = response.rect;
        let plot = Rect::from_min_max(pos2(area.min.x + NAMES, area.min.y), area.max);
        painter.rect_filled(area, 0.0, BG);
        let shown = plot.width() / w.width;

        // Zoom with the wheel, drag to look back, and snap to the present at the right edge
        let present = s.clock as f64 + 1.0;
        let follow = (present - shown as f64 * 0.94).max(0.0);
        let mut start = w.start.unwrap_or(follow);
        if let Some(at) = response.hover_pos().filter(|p| plot.contains(*p)) {
            let (scroll, zoom) = ui.input(|i| (i.smooth_scroll_delta(), i.zoom_delta()));
            let by = if ui.input(|i| i.modifiers.command) { zoom } else { zoom * (scroll.y * 0.004).exp() };
            if by != 1.0 {
                let clock = start + ((at.x - plot.min.x) / w.width) as f64;
                w.width = (w.width * by).clamp(1.5, 70.0);
                start = clock - ((at.x - plot.min.x) / w.width) as f64;
                w.start = Some(start);
            }
            if scroll.x != 0.0 {
                start -= (scroll.x / w.width) as f64;
                w.start = Some(start);
            }
        }
        if response.dragged() {
            start -= (response.drag_delta().x / w.width) as f64;
            w.start = Some(start);
        }
        start = start.clamp(s.oldest() as f64 - 1.0, present);
        if w.start.is_some() {
            w.start = (start < follow - 0.01).then_some(start);
        }
        let x = |clock: f64| plot.min.x + ((clock - start) * w.width as f64) as f32;
        let first = (start.floor().max(s.oldest() as f64)) as u64;
        let last = ((start + shown as f64).ceil() as u64).min(s.clock);

        // Ruler
        let clip = painter.with_clip_rect(plot);
        let every = [1u64, 2, 5, 10, 20, 50, 100, 200, 500].into_iter().find(|&e| e as f32 * w.width >= 46.0).unwrap_or(1000);
        for c in (first..=last).filter(|c| c % every == 0) {
            clip.text(pos2(x(c as f64) + 3.0, plot.min.y + RULER * 0.5), Align2::LEFT_CENTER, c, mono(9.5), FAINT);
            clip.vline(x(c as f64), plot.y_range(), Stroke::new(1.0, mix(BG, LINE, 0.55)));
        }

        let values: Vec<Values> = (first..=last).filter_map(|c| s.at(c)).collect();
        for (i, row) in rows.iter().enumerate() {
            let y = area.min.y + RULER + i as f32 * ROW;
            let (name, color, bits) = match row {
                Row::Port(p) => {
                    (s.ports[*p].name.clone(), if s.ports[*p].is_input { ACCENT } else { TEXT }, s.ports[*p].pins.len())
                }
                Row::Probe(p) => {
                    let (Probe::Lut(n) | Probe::Register(n)) = *p;
                    let name = s.placement.uses[n].as_ref().map(|u| title(&s.placement, u)).unwrap_or_default();
                    let register = matches!(p, Probe::Register(_));
                    (format!("{n}: {name}{}", if register { "" } else { " (LUT)" }), if register { REG } else { LUT }, 1)
                }
            };
            let of = |v: &Values| match row {
                Row::Port(p) => Session::port_value(&s.ports[*p], v),
                Row::Probe(Probe::Lut(n)) => (v.lut[*n] != s.placement.uses[*n].as_ref().is_some_and(|u| u.inverted)) as u32,
                Row::Probe(Probe::Register(n)) => s.register(*n, v) as u32,
            };
            painter.hline(area.x_range(), y + ROW, Stroke::new(1.0, mix(BG, LINE, 0.35)));
            let clip_name = painter.with_clip_rect(Rect::from_min_max(area.min, pos2(plot.min.x - 6.0, area.max.y)));
            clip_name.text(pos2(area.min.x + 8.0, y + ROW * 0.5), Align2::LEFT_CENTER, name, mono(11.0), color);

            // Stretches of equal value
            let mut at = 0;
            let (hi, lo) = (y + 4.0, y + ROW - 4.0);
            let mut line: Vec<Pos2> = vec![];
            while at < values.len() {
                let v = of(&values[at]);
                let end = (at..values.len()).find(|&e| of(&values[e]) != v).unwrap_or(values.len());
                let (x0, x1) = (x((first + at as u64) as f64), x((first + end as u64) as f64));
                if bits == 1 {
                    let level = if v == 1 { hi } else { lo };
                    line.extend([pos2(x0, level), pos2(x1, level)]);
                    if v == 1 {
                        clip.rect_filled(Rect::from_min_max(pos2(x0, hi), pos2(x1, lo)), 0.0, color.gamma_multiply(0.13));
                    }
                } else {
                    let slant = (w.width * 0.2).min(3.0);
                    let mid = (hi + lo) * 0.5;
                    let shape = vec![
                        pos2(x0, mid),
                        pos2(x0 + slant, hi),
                        pos2(x1 - slant, hi),
                        pos2(x1, mid),
                        pos2(x1 - slant, lo),
                        pos2(x0 + slant, lo),
                    ];
                    let fill = color.gamma_multiply(if v == 0 { 0.03 } else { 0.10 });
                    clip.add(Shape::convex_polygon(shape, fill, Stroke::new(1.0, color.gamma_multiply(0.75))));
                    let text = format!("{v:0w$X}", w = bits.div_ceil(4));
                    let seen = Rect::from_min_max(pos2(x0, hi), pos2(x1, lo)).intersect(plot);
                    if seen.width() > text.len() as f32 * 6.4 + 5.0 {
                        clip.text(seen.center(), Align2::CENTER_CENTER, text, mono(10.0), TEXT);
                    }
                }
                at = end;
            }
            if bits == 1 && line.len() > 1 {
                clip.add(Shape::line(line, Stroke::new(1.3, color)));
            }
        }

        // The clock under the pointer, and the one being shown
        let under = |p: Pos2| (start + ((p.x - plot.min.x) / w.width) as f64).floor().max(0.0) as u64;
        if let Some(p) = response.hover_pos().filter(|p| plot.contains(*p)) {
            let c = under(p);
            if (first..=last).contains(&c) {
                let r = Rect::from_min_max(pos2(x(c as f64), plot.min.y), pos2(x(c as f64 + 1.0), plot.max.y));
                clip.rect_filled(r, 0.0, TEXT.gamma_multiply(0.05));
                if response.clicked() {
                    *cursor = (c != s.clock).then_some(c);
                }
            }
        }
        if let Some(c) = *cursor {
            let r = Rect::from_min_max(pos2(x(c as f64), plot.min.y), pos2(x(c as f64 + 1.0), plot.max.y));
            clip.rect(r, 0.0, ACCENT.gamma_multiply(0.16), Stroke::new(1.0, ACCENT), StrokeKind::Inside);
        }
        painter.vline(plot.min.x, area.y_range(), Stroke::new(1.0, LINE));
    });
    debug_assert!(w.probes.iter().all(|p| matches!(p, Probe::Lut(n) | Probe::Register(n) if *n < N)));
}
