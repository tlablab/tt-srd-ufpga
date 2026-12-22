//! Drives the real window without a screen. Set UFPGA_SHOTS to a folder to save pictures of every step.
#![cfg(feature = "gui")]

use eframe::egui::{Event, Key, Modifiers, Pos2, vec2};
use egui_kittest::{Harness, kittest::Queryable};
use std::time::{Duration, Instant};
use ufpga_studio::gui::{EXAMPLES, Studio};

fn window() -> Harness<'static, Studio> {
    let shots = std::env::var_os("UFPGA_SHOTS").is_some();
    let b = Harness::builder().with_size(vec2(1500.0, 920.0)).with_max_steps(8);
    let b = if shots { b.wgpu() } else { b };
    b.build_eframe(|cc| Studio::new(&cc.egui_ctx, vec![]))
}

fn shot(h: &mut Harness<Studio>, name: &str) {
    if let Some(dir) = std::env::var_os("UFPGA_SHOTS") {
        h.run_steps(2);
        let image = h.render().expect("rendering");
        image.save(std::path::Path::new(&dir).join(format!("{name}.png"))).expect("saving a picture");
    }
}

fn wait(h: &mut Harness<Studio>) {
    let start = Instant::now();
    while h.state().building() {
        assert!(start.elapsed() < Duration::from_secs(60), "the build does not end");
        std::thread::sleep(Duration::from_millis(20));
        h.step();
    }
    h.run_steps(3);
}

#[test]
fn counter_from_build_to_waves() {
    let mut h = window();
    shot(&mut h, "0_building");
    wait(&mut h);
    shot(&mut h, "1_built");
    // Switch the enable on, run 40 clocks one at a time
    h.get_by_label("+16").click();
    h.run_steps(2);
    let before = h.state().pins().unwrap();
    assert_eq!(before, 0, "the counter stands still without its enable");
    h.state_mut().set_input("en", 1);
    for _ in 0..40 {
        h.key_press(Key::ArrowRight);
        h.step();
    }
    let late = h.state().latency().unwrap() as u32;
    assert_eq!(h.state().output("count"), Some(40 - late));
    h.state_mut().select(Some(7));
    shot(&mut h, "2_stepped");
    // Look back
    for _ in 0..5 {
        h.key_press(Key::ArrowLeft);
        h.step();
    }
    shot(&mut h, "3_back_in_time");
    h.key_press(Key::R);
    h.run_steps(2);
    assert_eq!(h.state().output("count"), Some(0));
}

#[test]
fn every_example_runs() {
    let mut h = window();
    for (i, (_, file, _)) in EXAMPLES.iter().enumerate() {
        let ctx = h.ctx.clone();
        h.state_mut().load_example(&ctx, i);
        wait(&mut h);
        assert!(h.state().latency().is_some(), "{file} was not placed: {:?}", h.state().problems());
        h.key_press(Key::Space);
        for _ in 0..50 {
            h.step();
        }
        shot(&mut h, &format!("example_{}", file.trim_end_matches(".sv")));
        h.key_press(Key::Space);
        h.step();
    }
}

#[test]
fn running_fast_and_looking_closely() {
    let mut h = window();
    let ctx = h.ctx.clone();
    let i = EXAMPLES.iter().position(|e| e.1 == "pwm.sv").unwrap();
    h.state_mut().load_example(&ctx, i);
    wait(&mut h);
    h.state_mut().set_input("duty", 64);
    h.state_mut().set_speed(1e6);
    h.key_press(Key::Space);
    let start = Instant::now();
    for _ in 0..60 {
        h.step();
    }
    let (clocks, brightness) = (h.state().clock().unwrap(), h.state().brightness("led").unwrap());
    println!("{clocks} clocks and 60 frames in {:?}", start.elapsed());
    assert!(clocks > 100_000, "only {clocks} clocks in 60 frames");
    assert!((brightness - 0.25).abs() < 0.02, "the LED glows at {brightness} for a duty of 1/4");
    shot(&mut h, "6_fast");
    // Zoom in on the middle of the fabric
    h.hover_at(Pos2::new(1080.0, 560.0));
    h.step();
    for _ in 0..4 {
        h.event(Event::Zoom(1.25));
        h.step();
    }
    shot(&mut h, "7_zoomed");
    h.set_size(vec2(1150.0, 640.0));
    h.key_press(Key::Space);
    h.run_steps(4);
    shot(&mut h, "8_small");
    let session = h.state_mut().session_mut().unwrap();
    let start = Instant::now();
    (0..1_000_000).for_each(|_| session.step());
    println!("one simulated clock takes {:.0} ns", start.elapsed().as_secs_f64() * 1e3);
}

#[test]
fn unsaved_changes_are_kept() {
    let mut h = window();
    wait(&mut h);
    let ctx = h.ctx.clone();
    h.state_mut().set_source("// my work\n");
    h.state_mut().load_example(&ctx, 1);
    h.run_steps(3);
    shot(&mut h, "9_unsaved");
    assert_eq!(h.state().source(), "// my work\n");
    h.get_by_label("Cancel").click();
    h.run_steps(3);
    assert_eq!(h.state().source(), "// my work\n");
    assert!(h.query_by_label("Discard changes").is_none());
    h.state_mut().load_example(&ctx, 1);
    h.run_steps(3);
    h.get_by_label("Discard changes").click();
    h.run_steps(3);
    assert_eq!(h.state().source(), EXAMPLES[1].2);
}

#[test]
fn mistakes_are_shown() {
    let mut h = window();
    wait(&mut h);
    h.state_mut().set_source("module t(input logic clk, output logic q);\n  always_ff @(posedge clk) q <= ~q\nendmodule\n");
    h.key_press_modifiers(Modifiers::COMMAND, Key::B);
    h.step();
    wait(&mut h);
    assert!(h.state().latency().is_none());
    assert!(h.state().problems().iter().any(|p| p.contains("syntax error")), "{:?}", h.state().problems());
    shot(&mut h, "4_error");
    for tab in ["Pins", "Settings", "Log"] {
        h.get_by_label(tab).click();
        h.run_steps(2);
        shot(&mut h, &format!("5_{}", tab.to_lowercase()));
    }
    h.hover_at(Pos2::new(700.0, 400.0));
    h.run_steps(2);
}
