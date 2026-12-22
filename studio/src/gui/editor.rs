//! Verilog editor: syntax colors, line numbers and marks on lines with errors.

use super::theme::*;
use eframe::egui::text::{LayoutJob, TextFormat};
use eframe::egui::{self, Align2, Color32, FontId, Frame, Margin, TextBuffer, TextEdit, Ui, pos2, vec2};

const KEYWORDS: &[&str] = &[
    "module",
    "endmodule",
    "input",
    "output",
    "inout",
    "assign",
    "always",
    "always_ff",
    "always_comb",
    "always_latch",
    "begin",
    "end",
    "if",
    "else",
    "case",
    "casez",
    "casex",
    "endcase",
    "default",
    "for",
    "while",
    "function",
    "endfunction",
    "task",
    "endtask",
    "return",
    "posedge",
    "negedge",
    "or",
    "generate",
    "endgenerate",
    "genvar",
    "initial",
    "typedef",
    "enum",
    "struct",
    "packed",
    "union",
    "package",
    "endpackage",
    "import",
    "unique",
    "priority",
    "automatic",
    "interface",
    "endinterface",
    "modport",
    "parameter",
    "localparam",
    "inside",
];
const TYPES: &[&str] =
    &["logic", "wire", "reg", "bit", "integer", "int", "byte", "signed", "unsigned", "tri", "shortint", "longint"];

const KEYWORD: Color32 = Color32::from_rgb(198, 146, 255);
const TYPE: Color32 = Color32::from_rgb(110, 190, 255);
const NUMBER: Color32 = Color32::from_rgb(255, 178, 102);
const COMMENT: Color32 = Color32::from_rgb(106, 119, 138);
const STRING: Color32 = Color32::from_rgb(150, 215, 135);
const ATTRIBUTE: Color32 = Color32::from_rgb(230, 205, 110);

/// Split source text into colored pieces.
fn highlight(text: &str, font: &FontId) -> LayoutJob {
    let mut job = LayoutJob::default();
    let bytes = text.as_bytes();
    let word = |b: u8| b.is_ascii_alphanumeric() || b == b'_' || b == b'$' || b >= 0x80;
    let until = |from: usize, end: &str| text[from..].find(end).map_or(text.len(), |p| from + p + end.len());
    let mut i = 0;
    while i < bytes.len() {
        let start = i;
        let rest = &text[i..];
        let next = bytes.get(i + 1).copied().unwrap_or(0);
        let color = if rest.starts_with("//") {
            i = text[i..].find('\n').map_or(text.len(), |p| i + p);
            COMMENT
        } else if rest.starts_with("/*") {
            i = until(i + 2, "*/");
            COMMENT
        } else if rest.starts_with("(*") && !rest.starts_with("(*)") {
            i = until(i + 2, "*)");
            ATTRIBUTE
        } else if bytes[i] == b'"' {
            i += 1;
            while i < bytes.len() && bytes[i] != b'"' && bytes[i] != b'\n' {
                i += if bytes[i] == b'\\' { 2 } else { 1 };
            }
            i = (i + 1).min(text.len());
            while !text.is_char_boundary(i) {
                i += 1;
            }
            STRING
        } else if bytes[i].is_ascii_digit() || bytes[i] == b'\'' && word(next) {
            i += 1;
            while i < bytes.len() && (word(bytes[i]) || bytes[i] == b'\'') {
                i += 1;
            }
            NUMBER
        } else if word(bytes[i]) || bytes[i] == b'`' {
            i += 1;
            while i < bytes.len() && word(bytes[i]) {
                i += 1;
            }
            match &text[start..i] {
                w if KEYWORDS.contains(&w) => KEYWORD,
                w if TYPES.contains(&w) => TYPE,
                w if w.starts_with(['$', '`']) => ATTRIBUTE,
                _ => TEXT,
            }
        } else {
            while i < bytes.len() && !word(bytes[i]) && !matches!(bytes[i], b'/' | b'(' | b'"' | b'\'' | b'`') {
                i += 1;
            }
            i = i.max(start + 1);
            mix(DIM, TEXT, 0.5)
        };
        job.append(&text[start..i], 0.0, TextFormat::simple(font.clone(), color));
    }
    job
}

/// The colored text of the last frame, so that it is only worked out again after a change.
#[derive(Default)]
pub struct Cache(String, LayoutJob);

/// Show the editor; true if the text changed. `marks` are lines with an error (true) or a warning.
pub fn show(ui: &mut Ui, text: &mut String, cache: &mut Cache, marks: &[(usize, bool)], scroll_to: Option<usize>) -> bool {
    let font = mono(12.5);
    let digits = text.lines().count().max(1).ilog10() as usize + 1;
    let gutter = 14.0 + 7.6 * digits.max(2) as f32;
    let mut changed = false;
    Frame::new().fill(BG).show(ui, |ui| {
        egui::ScrollArea::both().auto_shrink(false).show(ui, |ui| {
            let mut layouter = |ui: &Ui, text: &dyn TextBuffer, _wrap: f32| {
                if cache.0 != text.as_str() || cache.1.is_empty() {
                    *cache = Cache(text.as_str().into(), highlight(text.as_str(), &font));
                }
                ui.fonts_mut(|f| f.layout_job(cache.1.clone()))
            };
            let behind = ui.painter().add(egui::Shape::Noop);
            let edit = TextEdit::multiline(text)
                .id_salt("source")
                .code_editor()
                .frame(Frame::new().inner_margin(Margin { left: gutter as i8, right: 8, top: 6, bottom: 6 }))
                .desired_width(f32::INFINITY)
                .desired_rows(30)
                .layouter(&mut layouter)
                .show(ui);
            changed = edit.response.changed();
            let left = ui.clip_rect().min.x;
            let mut shapes = vec![];
            for (i, row) in edit.galley.rows.iter().enumerate() {
                let r = row.rect().translate(edit.galley_pos.to_vec2());
                if let Some(&(_, error)) = marks.iter().filter(|m| m.0 == i + 1).max_by_key(|m| m.1) {
                    let color = if error { ERROR } else { REG };
                    let band = egui::Rect::from_min_max(pos2(left, r.min.y), pos2(ui.clip_rect().max.x, r.max.y));
                    shapes.push(egui::Shape::rect_filled(band, 0.0, color.gamma_multiply(0.14)));
                    shapes.push(egui::Shape::rect_filled(
                        egui::Rect::from_min_size(band.min, vec2(3.0, band.height())),
                        0.0,
                        color,
                    ));
                }
                let color = if marks.iter().any(|m| m.0 == i + 1) { TEXT } else { FAINT };
                let at = pos2(edit.galley_pos.x - 9.0, r.center().y);
                ui.painter().text(at, Align2::RIGHT_CENTER, i + 1, mono(11.0), color);
                if scroll_to == Some(i + 1) {
                    ui.scroll_to_rect(r.expand2(vec2(0.0, 60.0)), None);
                }
            }
            ui.painter().set(behind, egui::Shape::Vec(shapes));
        });
    });
    changed
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn highlighting_keeps_the_text() {
        let samples = [
            "module t(input a); // x\n assign b = 4'hF; /* open",
            "(* pin = \"ui_in[0]\" *) input é; \"open\nstring\\",
            "always @(*) begin end '",
            "a/b `define X 'x '0 '",
            "\"\\é\"",
            "",
        ];
        for s in samples {
            assert_eq!(highlight(s, &mono(12.0)).text, s);
        }
    }
}
