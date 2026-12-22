//! A running design: the simulated chip, its input pins and a record of the past.

use crate::fabric::{N, Sim, Values};
use crate::place::Placement;
use std::collections::VecDeque;

/// Everything needed to work out all signals of one clock again.
#[derive(Clone, Copy)]
struct Moment {
    ui: u8,
    q: [bool; N],
}

/// Clocks that are remembered.
pub const MEMORY: usize = 100_000;

/// One port of the design, as a bus.
#[derive(Clone, Debug, PartialEq)]
pub struct Port {
    pub name: String,
    pub is_input: bool,
    /// Pin of each bit, the lowest first. `None` for bits that synthesis removed.
    pub pins: Vec<Option<usize>>,
}

pub struct Session {
    pub placement: Placement,
    pub ports: Vec<Port>,
    /// `ui_in`, as set by the user.
    pub ui: u8,
    pub clock: u64,
    sim: Sim,
    past: VecDeque<Moment>,
    /// Clocks in which each signal was 1 since the last call to `glow`: LUTs, registers, pins.
    ones: ([u32; N], [u32; N], [u32; 16]),
    ones_clocks: u32,
}

const NONE: ([u32; N], [u32; N], [u32; 16]) = ([0; N], [0; N], [0; 16]);

/// How bright to show each signal: 0 to 1.
#[derive(Clone, Copy)]
pub struct Glow {
    pub lut: [f32; N],
    pub q: [f32; N],
    pub pins: [f32; 16],
}

impl Default for Glow {
    fn default() -> Self {
        Self { lut: [0.0; N], q: [0.0; N], pins: [0.0; 16] }
    }
}

impl Session {
    pub fn new(placement: Placement) -> Self {
        let mut ports: Vec<Port> = vec![];
        let net = &placement.net;
        let inputs = net.inputs.iter().zip(&placement.input_pins).map(|(i, &p)| (&i.name, true, p));
        let outputs = net.outputs.iter().zip(&placement.output_pins).map(|(o, &p)| (&o.name, false, p));
        for (name, is_input, pin) in inputs.chain(outputs) {
            let (port, bit) = match name.strip_suffix(']').and_then(|n| n.rsplit_once('[')) {
                Some((port, bit)) => (port, bit.parse().unwrap_or(0)),
                None => (name.as_str(), 0),
            };
            let at = ports.iter().position(|p| p.name == port).unwrap_or_else(|| {
                ports.push(Port { name: port.into(), is_input, pins: vec![] });
                ports.len() - 1
            });
            let pins = &mut ports[at].pins;
            pins.resize(pins.len().max(bit + 1), None);
            pins[bit] = Some(pin);
        }
        ports.sort_by_key(|p| !p.is_input);
        let sim = placement.sim();
        Self { placement, ports, ui: 0, clock: 0, sim, past: VecDeque::new(), ones: NONE, ones_clocks: 0 }
    }

    /// Back to clock 0, as after a pulse on `rst_n`. The input pins stay as they are.
    pub fn reset(&mut self) {
        self.sim.reset();
        self.clock = 0;
        self.past.clear();
        self.ones = NONE;
        self.ones_clocks = 0;
    }

    /// One clock.
    pub fn step(&mut self) {
        let v = self.sim.eval(self.ui);
        self.ones.0.iter_mut().zip(&v.lut).for_each(|(a, x)| *a += *x as u32);
        self.ones.1.iter_mut().zip(&v.q).for_each(|(a, x)| *a += *x as u32);
        (0..16).for_each(|p| self.ones.2[p] += (v.pins >> p & 1) as u32);
        self.ones_clocks += 1;
        if self.past.len() == MEMORY {
            self.past.pop_front();
        }
        self.past.push_back(Moment { ui: self.ui, q: self.sim.q });
        self.sim.q = v.lut;
        self.clock += 1;
    }

    /// Signals right now, before the next clock edge.
    pub fn now(&self) -> Values {
        self.sim.eval(self.ui)
    }

    /// The oldest clock that is remembered.
    pub fn oldest(&self) -> u64 {
        self.clock - self.past.len() as u64
    }

    /// Signals at some clock, up to and including the present one.
    pub fn at(&self, clock: u64) -> Option<Values> {
        if clock == self.clock {
            return Some(self.now());
        }
        let m = self.past.get(clock.checked_sub(self.oldest())? as usize)?;
        Some(self.sim.eval_from(m.ui, m.q))
    }

    /// Brightness of every signal, averaged over the clocks since the last call.
    pub fn glow(&mut self) -> Option<Glow> {
        if self.ones_clocks == 0 {
            return None;
        }
        let k = 1.0 / self.ones_clocks as f32;
        let (lut, q, pins) = std::mem::replace(&mut self.ones, NONE);
        self.ones_clocks = 0;
        let share = |x: u32| x as f32 * k;
        let g = Glow { lut: lut.map(share), q: q.map(share), pins: pins.map(share) };
        Some(g)
    }

    /// Value of a port as a number.
    pub fn port_value(port: &Port, v: &Values) -> u32 {
        let word = if port.is_input { v.ui as u32 } else { v.pins as u32 };
        port.pins.iter().enumerate().fold(0, |x, (i, p)| x | p.map_or(0, |p| word >> p & 1) << i)
    }

    /// Set the pins of an input port.
    pub fn set_port(&mut self, port: usize, value: u32) {
        for (i, p) in self.ports[port].pins.iter().enumerate() {
            if let Some(p) = p {
                self.ui = self.ui & !(1 << p) | ((value >> i & 1) as u8) << p;
            }
        }
    }

    /// True value of a CLB's register: some are stored inverted.
    pub fn register(&self, n: usize, v: &Values) -> bool {
        v.q[n] != self.placement.uses[n].as_ref().is_some_and(|u| u.inverted)
    }
}
