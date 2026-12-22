//! Colors and shared drawing helpers. Green is a LUT output, amber a register, blue a CLB that only passes a signal on,
//! red-orange a wire outside the chip.

use eframe::egui::{self, Color32, CornerRadius, FontFamily, FontId, Margin, Stroke, TextStyle, Theme, vec2};

pub const BG: Color32 = Color32::from_rgb(12, 15, 21);
pub const PANEL: Color32 = Color32::from_rgb(19, 23, 31);
pub const RAISED: Color32 = Color32::from_rgb(29, 35, 46);
pub const LINE: Color32 = Color32::from_rgb(46, 54, 69);
pub const TEXT: Color32 = Color32::from_rgb(218, 225, 236);
pub const DIM: Color32 = Color32::from_rgb(143, 154, 172);
pub const FAINT: Color32 = Color32::from_rgb(88, 98, 116);
pub const LUT: Color32 = Color32::from_rgb(84, 224, 160);
pub const REG: Color32 = Color32::from_rgb(255, 188, 84);
pub const RELAY: Color32 = Color32::from_rgb(132, 164, 255);
pub const WIRE: Color32 = Color32::from_rgb(255, 122, 92);
pub const ACCENT: Color32 = Color32::from_rgb(74, 144, 240);
pub const ERROR: Color32 = Color32::from_rgb(255, 112, 112);
/// An unlit lamp.
pub const OFF: Color32 = Color32::from_rgb(40, 47, 60);

pub fn mix(a: Color32, b: Color32, t: f32) -> Color32 {
    a.lerp_to_gamma(b, t.clamp(0.0, 1.0))
}

pub fn mono(size: f32) -> FontId {
    FontId::new(size, FontFamily::Monospace)
}

pub fn sans(size: f32) -> FontId {
    FontId::new(size, FontFamily::Proportional)
}

pub fn apply(ctx: &egui::Context) {
    ctx.set_theme(Theme::Dark);
    ctx.all_styles_mut(|s| {
        s.text_styles = [
            (TextStyle::Heading, sans(17.0)),
            (TextStyle::Body, sans(13.5)),
            (TextStyle::Button, sans(13.5)),
            (TextStyle::Small, sans(11.5)),
            (TextStyle::Monospace, mono(12.5)),
        ]
        .into();
        s.spacing.item_spacing = vec2(7.0, 6.0);
        s.spacing.button_padding = vec2(9.0, 4.0);
        s.spacing.menu_margin = Margin::same(8);
        s.interaction.tooltip_delay = 0.25;
        let v = &mut s.visuals;
        v.panel_fill = PANEL;
        v.window_fill = PANEL;
        v.window_stroke = Stroke::new(1.0, LINE);
        v.extreme_bg_color = BG;
        v.faint_bg_color = RAISED;
        v.override_text_color = Some(TEXT);
        v.weak_text_color = Some(DIM);
        v.hyperlink_color = ACCENT;
        v.selection.bg_fill = ACCENT.gamma_multiply(0.45);
        v.selection.stroke = Stroke::new(1.0, TEXT);
        v.slider_trailing_fill = true;
        for w in [
            &mut v.widgets.noninteractive,
            &mut v.widgets.inactive,
            &mut v.widgets.hovered,
            &mut v.widgets.active,
            &mut v.widgets.open,
        ] {
            w.corner_radius = CornerRadius::same(5);
        }
        v.widgets.noninteractive.bg_stroke = Stroke::new(1.0, LINE);
        for (w, fill, line) in [
            (&mut v.widgets.inactive, RAISED, LINE),
            (&mut v.widgets.hovered, mix(RAISED, TEXT, 0.09), FAINT),
            (&mut v.widgets.active, mix(RAISED, TEXT, 0.16), DIM),
            (&mut v.widgets.open, mix(RAISED, TEXT, 0.09), FAINT),
        ] {
            w.bg_fill = fill;
            w.weak_bg_fill = fill;
            w.bg_stroke = Stroke::new(1.0, line);
            w.expansion = 0.0;
        }
    });
}
