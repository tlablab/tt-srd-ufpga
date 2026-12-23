//! Placement and routing on the CLB chain.
//!
//! The fabric has no routing apart from what the LUT inputs can select: pins, and the four CLBs before. So placement
//! and routing are one problem. Every CLB gets a label: a signal, and how many clocks late the CLB produces it. A CLB
//! either computes its signal or relays it from another CLB, and its register gives the same signal one clock later.
//! A LUT input is satisfied if one of its sources carries the right signal with the right delay.
//!
//! Three things make designs fit that would not otherwise: signals can be computed in several places, parts of the
//! design can run some clocks late (with all outputs late by the same amount), and wires outside the chip can take an
//! output pin back to an input pin. Simulated annealing searches over all of them, on all processor cores.
//!
//! The same search works for a fabric with wires between its groups ([`Outside`]). There, each group has a few lines
//! that can carry any input pin or any export, and the search also decides what is on them.

use crate::fabric::*;
use crate::history::{self, History};
use crate::netlist::{NetSim, Netlist, Tap};
use std::sync::Mutex;
use std::sync::atomic::{AtomicBool, AtomicU64, Ordering::Relaxed};
use std::time::{Duration, Instant};

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Options {
    /// Most clocks that the outputs may come late.
    pub max_latency: usize,
    /// Most wires from output pins to input pins.
    pub max_jumpers: usize,
    /// Give up after this long.
    pub seconds: f32,
}

impl Default for Options {
    fn default() -> Self {
        Self { max_latency: 20, max_jumpers: 4, seconds: 30.0 }
    }
}

/// What one CLB does in the placed design.
#[derive(Clone, Debug, PartialEq)]
pub struct Use {
    /// The LUT's output: a signal, and its age compared with a design that runs on time.
    pub tap: Tap,
    /// Only passes the signal on.
    pub relay: bool,
    /// The stored register value is inverted, as registers can only start at 0.
    pub inverted: bool,
    /// LUT inputs in use: (input, what it carries).
    pub inputs: Vec<(usize, Tap)>,
}

#[derive(Clone, Debug)]
pub struct Placement {
    pub net: Netlist,
    pub fabric: Fabric,
    pub bits: Bitstream,
    /// What each group's lines are connected to, in a fabric that has them.
    pub lines: Vec<[Option<Source>; LINES]>,
    pub jumpers: Vec<Jumper>,
    /// Clocks that every output is late.
    pub latency: usize,
    pub uses: Vec<Option<Use>>,
    /// Pin of each netlist input and output.
    pub input_pins: Vec<usize>,
    pub output_pins: Vec<usize>,
    pub seconds: f32,
    history: Vec<Vec<bool>>,
    /// Outputs that are right from the first clock; others see a rarely changing input and may start wrong.
    sure: Vec<bool>,
}

impl Placement {
    pub fn used(&self) -> usize {
        self.uses.iter().flatten().count()
    }

    pub fn relays(&self) -> usize {
        self.uses.iter().flatten().filter(|u| u.relay).count()
    }
}

/// Shared with the user interface while a search runs.
#[derive(Default)]
pub struct Progress {
    pub cancel: AtomicBool,
    /// Annealing runs finished.
    pub runs: AtomicU64,
    /// Fewest unconnected inputs seen so far, plus one (0 = none yet).
    pub open: AtomicU64,
}

// ---------------------------------------------------------------------------------------------------------------------
// The search
// ---------------------------------------------------------------------------------------------------------------------

/// Signal and delay in one number.
type Label = u16;
const NONE: Label = u16::MAX;
const fn label(sig: usize, delay: usize) -> Label {
    (sig << 8 | delay) as u16
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
struct Slot {
    label: Label,
    relay: bool,
    ff: bool,
}
const EMPTY: Slot = Slot { label: NONE, relay: false, ff: false };

/// Contents of an input pin: nothing, an input of the design (its number), or a wire from output pin `WIRE + p`.
const FREE: u8 = 0xFF;
const WIRE: u8 = 0x80;

/// Where a line from outside comes from, besides a CLB or a pin (`N`).
const NOT_ASKED: u8 = 0xFE;
const NOWHERE: u8 = 0xFF;
const GROUPS: usize = N.div_ceil(GROUP);

#[derive(Clone, Copy)]
struct State {
    slots: [Slot; N],
    /// What the lines of each group should carry.
    lines: [[Label; LINES]; GROUPS],
    ui: [u8; N_UI],
    out: [u8; N_PIN],
}

#[derive(Clone, Copy, Debug)]
enum Bad {
    /// LUT input: CLB and wanted label.
    In(u8, Label),
    /// Output number.
    Out(u8),
    /// Line from outside that nothing drives: group and line.
    Line(u8, u8),
    /// A pin shows a register that has to be stored inverted.
    Inverted(u8),
    /// Relays that feed each other through a wire outside.
    Loop,
}

/// How a LUT input is connected: input, select value and the CLB it comes from (or `N` for a design input).
#[derive(Clone, Copy, Default)]
struct Pick {
    fanin: u8,
    j: u8,
    sel: u8,
    from: u8,
}

struct Eval {
    cost: i32,
    bad: [Bad; 80],
    n_bad: usize,
    live: u64,
    /// CLBs whose register is read.
    regs: u64,
    /// Source of each line that is used.
    lines: [[u8; LINES]; GROUPS],
    picks: [[Pick; K]; N],
    n_picks: [u8; N],
}

impl Eval {
    fn push(&mut self, b: Bad, cost: i32) {
        self.cost += cost;
        if self.n_bad < self.bad.len() {
            self.bad[self.n_bad] = b;
            self.n_bad += 1;
        }
    }
}

struct Problem<'a> {
    f: &'a Fabric,
    net: &'a Netlist,
    history: &'a History,
    v: usize,
    latency: usize,
    jumpers: usize,
    /// (signal, age, any age will do) of each node's fanins.
    fanins: Vec<Vec<(usize, usize, bool)>>,
    /// Nodes without inputs, which are the same at any time.
    constant: Vec<bool>,
    /// Wanted label of each output.
    wanted: Vec<Label>,
    fixed_ui: [bool; N_UI],
    free_out: Vec<usize>,
}

struct Rng(u64);
impl Rng {
    fn next(&mut self) -> u32 {
        self.0 ^= self.0 << 13;
        self.0 ^= self.0 >> 7;
        self.0 ^= self.0 << 17;
        (self.0.wrapping_mul(0x2545F4914F6CDD1D) >> 32) as u32
    }
    fn below(&mut self, n: usize) -> usize {
        ((self.next() as u64 * n as u64) >> 32) as usize
    }
    fn chance(&mut self, percent: usize) -> bool {
        self.below(100) < percent
    }
    fn unit(&mut self) -> f32 {
        self.next() as f32 / u32::MAX as f32
    }
}

/// Mix of moves, in percent: mending what is broken, and moving runs of CLBs. Long chains such as counters want many of
/// the latter, tangled logic few, so runs differ.
#[derive(Clone, Copy)]
struct Style {
    fix: usize,
    runs: usize,
}
const STYLES: [Style; 2] = [Style { fix: 80, runs: 20 }, Style { fix: 50, runs: 60 }];

const COST_MISSING: i32 = 40;
const COST_NOWHERE: i32 = 30;
const COST_FAR: i32 = 20;

impl<'a> Problem<'a> {
    fn new(f: &'a Fabric, net: &'a Netlist, history: &'a History, latency: usize, jumpers: usize) -> Self {
        let v = net.nodes.len();
        let any = |n: usize, sig: usize| sig >= v && net.inputs[sig - v].is_static && history.forward[n];
        let fanins = net.nodes.iter().enumerate();
        let fanins = fanins.map(|(n, node)| node.fanins.iter().map(|f| (f.sig, f.age, any(n, f.sig))).collect()).collect();
        let mut fixed_ui = [false; N_UI];
        net.inputs.iter().filter_map(|i| i.pin).for_each(|p| fixed_ui[p] = true);
        Self {
            f,
            net,
            history,
            v,
            latency,
            jumpers,
            fanins,
            constant: (0..net.n_signals()).map(|s| s < v && net.nodes[s].fanins.is_empty() && net.init[s].is_empty()).collect(),
            wanted: net.outputs.iter().map(|o| label(o.tap.sig, o.tap.age + latency)).collect(),
            fixed_ui,
            free_out: (0..net.outputs.len()).filter(|&o| net.outputs[o].pin.is_none()).collect(),
        }
    }

    fn start(&self, rng: &mut Rng) -> State {
        let mut st = State { slots: [EMPTY; N], lines: [[NONE; LINES]; GROUPS], ui: [FREE; N_UI], out: [FREE; N_PIN] };
        for (i, input) in self.net.inputs.iter().enumerate() {
            if let Some(p) = input.pin {
                st.ui[p] = i as u8;
            }
        }
        for (i, _) in self.net.inputs.iter().enumerate().filter(|(_, i)| i.pin.is_none()) {
            let free: Vec<usize> = (0..N_UI).filter(|&p| st.ui[p] == FREE).collect();
            st.ui[free[rng.below(free.len())]] = i as u8;
        }
        let taken = |p: usize| self.f.pins[p].1 || self.net.outputs.iter().any(|o| o.pin == Some(p));
        let mut free: Vec<usize> = (0..N_PIN).filter(|&p| !taken(p)).collect();
        for (o, output) in self.net.outputs.iter().enumerate() {
            st.out[o] = match output.pin {
                Some(p) => p as u8,
                None if free.is_empty() => 15,
                None => free.swap_remove(rng.below(free.len())) as u8,
            };
        }
        st
    }

    /// The register of a CLB starts at 1 in the design.
    fn starts_high(&self, l: Label) -> bool {
        self.history.value[(l >> 8) as usize].get((l & 0xFF) as usize).copied().unwrap_or(false)
    }

    fn same(&self, a: Label, b: Label) -> bool {
        a == b || a != NONE && b != NONE && a >> 8 == b >> 8 && self.constant[(b >> 8) as usize]
    }

    fn slot_fanins(&self, s: Slot, out: &mut [(Label, bool); K]) -> usize {
        let (sig, delay) = ((s.label >> 8) as usize, (s.label & 0xFF) as usize);
        if s.relay {
            out[0] = (s.label, false);
            return 1;
        }
        for (i, &(f, age, any)) in self.fanins[sig].iter().enumerate() {
            out[i] = (label(f, age + delay), any);
        }
        self.fanins[sig].len()
    }

    /// How hard it looks to bring a signal from CLB `m` to CLB `p`.
    fn distance(&self, m: usize, have: Label, p: usize, want: Label) -> i32 {
        let clocks = (want & 0xFF) as i32 - (have & 0xFF) as i32;
        if self.f.outside.is_some() {
            // Every group is one clock away
            return match clocks {
                1.. => 3 * clocks.min(10),
                0 if m / GROUP == p / GROUP => 6,
                0 => 12,
                _ => 10 - 3 * clocks.max(-10),
            };
        }
        let d = (p + self.f.clbs - m) % self.f.clbs;
        let hops = d.div_ceil(4) as i32;
        match clocks {
            1.. if hops <= clocks => 3 * clocks.min(10),
            1.. => 3 * clocks.min(10) + 4 * (hops - clocks),
            0 => 6 + 2 * hops,
            _ => 10 - 3 * clocks.max(-10) + hops,
        }
        .min(50)
    }

    fn eval(&self, st: &State) -> Eval {
        let mut e = Eval {
            cost: 0,
            bad: [Bad::Loop; 80],
            n_bad: 0,
            live: 0,
            regs: 0,
            lines: [[NOT_ASKED; LINES]; GROUPS],
            picks: [[Pick::default(); K]; N],
            n_picks: [0; N],
        };
        // Labels on every wire
        let (mut q, mut out) = ([NONE; N], [NONE; N]);
        for (p, s) in st.slots.iter().enumerate() {
            if s.label != NONE {
                q[p] = s.label + 1;
                out[p] = s.label + s.ff as u16;
            }
        }
        let mut ui = [(NONE, N as u8); N_UI];
        for (k, &c) in st.ui.iter().enumerate() {
            if c == FREE {
            } else if c < WIRE {
                ui[k].0 = label(self.v + c as usize, 0);
            } else {
                let p = self.f.pins[(c - WIRE) as usize].0;
                ui[k] = (out[p as usize], p);
            }
        }
        let (mut stack, mut top) = ([0u8; N + 1], 0);
        let mut placed = 0u128;
        let mut shown = 0u64; // CLBs whose LUT output is on a pin
        macro_rules! mark {
            ($p:expr) => {
                if e.live >> $p & 1 == 0 {
                    e.live |= 1 << $p;
                    stack[top] = $p as u8;
                    top += 1;
                }
            };
        }
        // The best place that has a signal at all, when it cannot be reached
        let nearest = |p: usize, want: Label| {
            let mut best: Option<(i32, usize)> = None;
            for (m, s) in st.slots.iter().enumerate() {
                if s.label != NONE && s.label >> 8 == want >> 8 && (m != p || s.label != want) {
                    let d = self.distance(m, s.label, p, want);
                    if best.is_none_or(|b| d < b.0) {
                        best = Some((d, m));
                    }
                }
            }
            best
        };

        for (o, &want) in self.wanted.iter().enumerate() {
            let (p, register) = self.f.pins[st.out[o] as usize];
            let p = p as usize;
            let have = if register { q[p] } else { out[p] };
            if self.same(have, want) {
                mark!(p);
                if register || st.slots[p].ff {
                    e.regs |= 1 << p;
                    if self.starts_high(st.slots[p].label) {
                        e.push(Bad::Inverted(p as u8), COST_FAR);
                    }
                } else {
                    shown |= 1 << p;
                }
            } else if let Some((d, m)) = nearest(p, want) {
                e.push(Bad::Out(o as u8), COST_FAR + d);
                mark!(m);
            } else {
                e.push(Bad::Out(o as u8), COST_NOWHERE);
            }
        }

        while top > 0 {
            top -= 1;
            let p = stack[top] as usize;
            let s = st.slots[p];
            if !s.relay {
                placed |= 1 << (s.label >> 8);
            }
            let mut want = [(NONE, false); K];
            let n = self.slot_fanins(s, &mut want);
            // Sources that carry each wanted label
            let mut opts = [[(0u8, NO); K]; K]; // [fanin][input] = (select, CLB)
            const NO: u8 = 0xFF;
            for j in 0..K {
                let (a, b) = (self.f.near[p][j] as usize, self.f.far[p][j] as usize);
                let near = if same_group(p, j + 1) { out[a] } else { q[a] };
                let two = match &self.f.outside {
                    None => [ui[2 * j], ui[2 * j + 1]],
                    Some(o) => o.lines[j].map(|l| (st.lines[p / GROUP][l], N as u8)),
                };
                for (i, &(w, any)) in want[..n].iter().enumerate() {
                    if q[b] == w {
                        opts[i][j] = (3, b as u8);
                    } else if near == w {
                        opts[i][j] = (2, a as u8);
                    } else {
                        for (h, (l, from)) in two.into_iter().enumerate() {
                            if l == w || any && l != NONE && l >> 8 == w >> 8 {
                                opts[i][j] = (h as u8, from);
                            }
                        }
                    }
                }
            }
            // Give each fanin its own LUT input
            let mut choice = [K; K];
            assign(&opts, n, &mut choice);
            let mut np = 0;
            for i in 0..n {
                if choice[i] < K {
                    let j = choice[i];
                    let (sel, mut from) = opts[i][j];
                    let mut registered = false;
                    if let Some(o) = &self.f.outside
                        && sel < 2
                    {
                        let (g, line) = (p / GROUP, o.lines[j][sel as usize]);
                        if e.lines[g][line] == NOT_ASKED {
                            let want = st.lines[g][line];
                            let at = if o.registered { &q } else { &out };
                            let all = || o.exports.iter().copied().filter(|&m| at[m] == want);
                            e.lines[g][line] = if (want >> 8) as usize >= self.v && want & 0xFF == 0 {
                                N as u8
                            } else if let Some(m) = all().find(|&m| e.live >> m & 1 == 1).or_else(|| all().next()) {
                                m as u8
                            } else {
                                e.push(Bad::Line(g as u8, line as u8), COST_FAR);
                                if let Some((d, m)) = nearest(p, want) {
                                    e.cost += d;
                                    mark!(m);
                                } else if (want >> 8) as usize >= self.v {
                                    e.cost += 3 * (want & 0xFF).min(10) as i32;
                                } else {
                                    e.cost += COST_NOWHERE - COST_FAR;
                                }
                                NOWHERE
                            };
                        }
                        (from, registered) = (e.lines[g][line], o.registered);
                    }
                    e.picks[p][np] = Pick { fanin: i as u8, j: j as u8, sel, from };
                    np += 1;
                    if (from as usize) < N {
                        let m = from as usize;
                        let comb = (sel < 2 && !registered || sel == 2 && same_group(p, j + 1)) && !st.slots[m].ff;
                        if !comb {
                            e.regs |= 1 << m;
                        }
                        mark!(m);
                    }
                } else {
                    let w = want[i].0;
                    if let Some((d, m)) = nearest(p, w) {
                        e.push(Bad::In(p as u8, w), COST_FAR + d);
                        mark!(m);
                    } else if (w >> 8) as usize >= self.v {
                        e.push(Bad::In(p as u8, w), COST_FAR + 3 * (w & 0xFF).min(10) as i32);
                    } else {
                        e.push(Bad::In(p as u8, w), COST_NOWHERE);
                    }
                }
            }
            e.n_picks[p] = np as u8;
        }
        // A LUT output on a pin must not be inverted for the sake of its register
        let mut both = shown & e.regs;
        while both != 0 {
            let p = both.trailing_zeros() as usize;
            both &= both - 1;
            if self.starts_high(st.slots[p].label) {
                e.push(Bad::Inverted(p as u8), COST_FAR);
            }
        }
        let around = match &self.f.outside {
            None => st.ui.iter().any(|&c| c != FREE && c >= WIRE),
            Some(o) => !o.registered,
        };
        if around && self.has_comb_loop(st, &e) {
            e.push(Bad::Loop, 100);
        }
        e.cost += COST_MISSING * (self.v as i32 - placed.count_ones() as i32) + e.live.count_ones() as i32;
        e
    }

    /// Relays can feed each other in a circle through wires outside the chip.
    fn has_comb_loop(&self, st: &State, e: &Eval) -> bool {
        // Repeatedly remove CLBs whose combinational sources are all removed
        let mut left = e.live;
        loop {
            let before = left;
            for p in 0..self.f.clbs {
                if left >> p & 1 == 0 {
                    continue;
                }
                let waits = e.picks[p][..e.n_picks[p] as usize].iter().any(|k| {
                    let m = k.from as usize;
                    let comb = k.sel < 2 || k.sel == 2 && same_group(p, k.j as usize + 1);
                    m < N && comb && !st.slots[m].ff && left >> m & 1 == 1
                });
                if !waits {
                    left &= !(1 << p);
                }
            }
            if left == before {
                return left != 0;
            }
        }
    }

    /// Put `s` in CLB `m`: over what is there, or by shifting CLBs along to the nearest unused one.
    fn put(&self, st: &mut State, e: &Eval, m: usize, s: Slot, rng: &mut Rng) {
        let n = self.f.clbs;
        if self.f.outside.is_some() && e.live >> m & 1 == 1 && rng.chance(60) {
            // Shifting CLBs would tear all groups apart, and here any other place is as close
            let unused: Vec<usize> = (0..n).filter(|&x| e.live >> x & 1 == 0).collect();
            if !unused.is_empty() {
                st.slots[unused[rng.below(unused.len())]] = st.slots[m];
            }
        } else if e.live >> m & 1 == 1 && rng.chance(50) {
            let back = rng.chance(50);
            let step = |x: usize| if back { (x + n - 1) % n } else { (x + 1) % n };
            let mut end = m;
            for _ in 0..n {
                if e.live >> end & 1 == 0 {
                    break;
                }
                end = step(end);
            }
            if e.live >> end & 1 == 0 {
                let mut x = m;
                let mut carry = st.slots[m];
                while x != end {
                    x = step(x);
                    std::mem::swap(&mut carry, &mut st.slots[x]);
                }
            }
        }
        st.slots[m] = s;
    }

    /// A slot that makes `l` by computing it or by relaying it.
    fn maker(&self, l: Label, ff: bool, rng: &mut Rng) -> Slot {
        let (sig, delay) = ((l >> 8) as usize, (l & 0xFF) as usize);
        let relay = sig >= self.v || delay > self.history.limit[sig] || rng.chance(45);
        Slot { label: l, relay, ff }
    }

    fn retime(&self, s: Slot, rng: &mut Rng) -> Slot {
        let (sig, delay) = ((s.label >> 8) as usize, (s.label & 0xFF) as usize);
        let max = if s.relay || sig >= self.v { self.latency + self.net.max_age() + 1 } else { self.history.limit[sig] };
        let to = if rng.chance(50) { delay + 1 } else { delay.saturating_sub(1) };
        Slot { label: label(sig, to.min(max).min(250)), ..s }
    }

    fn swap_ui(&self, st: &mut State, a: usize, rng: &mut Rng) {
        let b = rng.below(N_UI);
        if !self.fixed_ui[a] && !self.fixed_ui[b] {
            st.ui.swap(a, b);
        }
    }

    /// Change something at random.
    fn propose(&self, st: &mut State, e: &Eval, style: Style, rng: &mut Rng) {
        if self.f.outside.is_some() {
            let old = st.slots;
            self.change(st, e, style, rng);
            self.reroute(st, &old, e, rng);
        } else {
            self.change(st, e, style, rng);
        }
    }

    /// After CLBs have changed, let the lines of their groups carry what they need.
    fn reroute(&self, st: &mut State, old: &[Slot; N], e: &Eval, rng: &mut Rng) {
        let changed = (0..self.f.clbs).filter(|&p| st.slots[p] != old[p]).fold(0u64, |c, p| c | 1 << p);
        if changed == 0 {
            return;
        }
        let busy = e.live | changed;
        let q = |m: usize| if st.slots[m].label == NONE { NONE } else { st.slots[m].label + 1 };
        for g in 0..self.f.clbs / GROUP {
            // The CLBs of a group also see the four before it
            let sees = (0..2 * GROUP).any(|i| changed >> ((GROUP * g + GROUP + self.f.clbs - 1 - i) % self.f.clbs) & 1 == 1);
            if !sees {
                continue;
            }
            let (mut wants, mut n) = ([NONE; GROUP * K], 0);
            for p in (GROUP * g..GROUP * (g + 1)).filter(|&p| busy >> p & 1 == 1 && st.slots[p].label != NONE) {
                let mut want = [(NONE, false); K];
                let count = self.slot_fanins(st.slots[p], &mut want);
                for &(w, any) in &want[..count] {
                    let inside = (0..K).any(|j| {
                        let a = self.f.near[p][j] as usize;
                        let near = if same_group(p, j + 1) && !st.slots[a].ff { st.slots[a].label } else { q(a) };
                        w == near || w == q(self.f.far[p][j] as usize)
                    });
                    let w = if any { w & 0xFF00 } else { w };
                    if !inside && !wants[..n].contains(&w) {
                        wants[n] = w;
                        n += 1;
                    }
                }
            }
            for &w in &wants[..n] {
                if st.lines[g].contains(&w) {
                    continue;
                }
                // Over what nobody wants: an unused line if there is one
                let start = rng.below(LINES);
                let mut spare = (0..LINES).map(|i| (start + i) % LINES).filter(|&l| !wants[..n].contains(&st.lines[g][l]));
                let Some(any) = spare.clone().next() else { break };
                let line = spare.find(|&l| e.lines[g][l] == NOT_ASKED).unwrap_or(any);
                st.lines[g][line] = w;
            }
        }
    }

    /// Bring `want` into group `g` on a line, preferably an unused one.
    fn ask(&self, st: &mut State, e: &Eval, g: usize, want: Label, rng: &mut Rng) {
        let start = rng.below(LINES);
        let mut lines = (0..LINES).map(|i| (start + i) % LINES);
        let line = lines.find(|&l| e.lines[g][l] == NOT_ASKED).unwrap_or(start);
        st.lines[g][line] = want;
    }

    /// Mend a connection in a fabric with wires between the groups.
    fn mend(&self, st: &mut State, e: &Eval, bad: Bad, outside: &Outside, rng: &mut Rng) {
        let n = self.f.clbs;
        match bad {
            Bad::In(p, want) => {
                let (p, sig, delay) = (p as usize, (want >> 8) as usize, (want & 0xFF) as usize);
                let g = p / GROUP;
                let far = delay > 0 || sig >= self.v || !outside.registered;
                match rng.below(20) {
                    0..7 if far => self.ask(st, e, g, want, rng),
                    // Another line is seen by other LUT inputs
                    7..10 => st.lines[g].swap(rng.below(LINES), rng.below(LINES)),
                    10..13 if delay > 0 => {
                        let m = (p + n - rng.below(5)) % n;
                        let s = self.maker(want - 1, rng.chance(50), rng);
                        self.put(st, e, m, s, rng);
                    }
                    0..15 if p % GROUP > 0 => {
                        let m = p - 1 - rng.below(p % GROUP);
                        let s = self.maker(want, false, rng);
                        self.put(st, e, m, s, rng);
                    }
                    0..16 => st.slots[p] = self.retime(st.slots[p], rng),
                    16..18 => {
                        // Trade places inside the group
                        let at = |r: usize| GROUP * g + r;
                        st.slots.swap(at(rng.below(GROUP)), at(rng.below(GROUP)));
                    }
                    _ => {
                        // Move the CLB to the group where the signal is
                        let near: Vec<usize> = (0..n).filter(|&m| st.slots[m].label >> 8 == want >> 8).collect();
                        if !near.is_empty() {
                            let to = near[rng.below(near.len())] / GROUP * GROUP + rng.below(GROUP);
                            if rng.chance(50) {
                                st.slots.swap(p, to);
                            } else {
                                self.put(st, e, to, st.slots[p], rng);
                            }
                        }
                    }
                }
            }
            Bad::Line(g, line) => {
                let want = st.lines[g as usize][line as usize];
                if want == NONE {
                    return;
                }
                // What would do if it were exported, or a new CLB
                let to = outside.exports[rng.below(outside.exports.len())];
                let fits = |s: &Slot| {
                    s.label != NONE && if outside.registered { s.label + 1 == want } else { s.label + s.ff as u16 == want }
                };
                let have: Vec<usize> = (0..n).filter(|&m| fits(&st.slots[m])).collect();
                if !have.is_empty() && rng.chance(70) {
                    let m = have[rng.below(have.len())];
                    if rng.chance(70) {
                        let near: Vec<usize> = outside.exports.iter().copied().filter(|x| x / GROUP == m / GROUP).collect();
                        st.slots.swap(m, if near.is_empty() { to } else { near[rng.below(near.len())] });
                    } else {
                        self.put(st, e, to, st.slots[m], rng);
                    }
                } else if want & 0xFF > 0 {
                    let s = self.maker(want - 1, !outside.registered || rng.chance(50), rng);
                    self.put(st, e, to, s, rng);
                } else if !outside.registered {
                    let s = self.maker(want, false, rng);
                    self.put(st, e, to, s, rng);
                } else {
                    st.lines[g as usize][line as usize] = NONE;
                }
            }
            _ => unreachable!("the same in all fabrics"),
        }
    }

    fn change(&self, st: &mut State, e: &Eval, style: Style, rng: &mut Rng) {
        let n = self.f.clbs;
        // A loop between groups has no wire outside the chip to change: any move may open it
        let stuck = |b: Bad| matches!(b, Bad::Loop) && self.f.outside.is_some();
        if e.n_bad > 0
            && rng.chance(style.fix)
            && let bad = e.bad[rng.below(e.n_bad)]
            && !stuck(bad)
        {
            if let (Bad::In(..) | Bad::Line(..), Some(o)) = (bad, &self.f.outside) {
                return self.mend(st, e, bad, o, rng);
            }
            match bad {
                Bad::Line(..) => unreachable!("only with wires between the groups"),
                Bad::In(p, want) => {
                    let (p, sig, delay) = (p as usize, (want >> 8) as usize, (want & 0xFF) as usize);
                    if sig >= self.v && delay == 0 && rng.chance(60) {
                        let k = st.ui.iter().position(|&c| c as usize == sig - self.v).unwrap();
                        return self.swap_ui(st, k, rng);
                    }
                    match rng.below(20) {
                        0..9 if delay > 0 => {
                            let m = (p + n - 1 - rng.below(4)) % n;
                            let ff = rng.chance(50);
                            let s = self.maker(want - 1, ff, rng);
                            self.put(st, e, m, s, rng);
                        }
                        0..13 if p % GROUP > 0 => {
                            let m = p - 1 - rng.below(p % GROUP);
                            let s = self.maker(want, false, rng);
                            self.put(st, e, m, s, rng);
                        }
                        0..14 => st.slots[p] = self.retime(st.slots[p], rng),
                        14..18 => {
                            // Move the CLB to where the signal is
                            let near: Vec<usize> = (0..n).filter(|&m| st.slots[m].label >> 8 == want >> 8).collect();
                            if !near.is_empty() {
                                let to = (near[rng.below(near.len())] + 1 + rng.below(4)) % n;
                                let s = st.slots[p];
                                if rng.chance(50) {
                                    st.slots.swap(p, to);
                                } else {
                                    self.put(st, e, to, s, rng);
                                }
                            }
                        }
                        _ if self.jumpers > 0 => self.wire(st, e, Some(want), rng),
                        _ => st.slots[p] = self.maker(st.slots[p].label, st.slots[p].ff, rng),
                    }
                }
                Bad::Out(o) => {
                    let want = self.wanted[o as usize];
                    let (p, register) = self.f.pins[st.out[o as usize] as usize];
                    if self.free_out.contains(&(o as usize)) && rng.chance(50) {
                        return self.move_output(st, o as usize, rng);
                    }
                    let registered = register || rng.chance(50);
                    let s = match (registered, want & 0xFF) {
                        (true, 1..) => self.maker(want - 1, true, rng),
                        _ => self.maker(want, false, rng),
                    };
                    self.put(st, e, p as usize, s, rng);
                }
                Bad::Inverted(p) => {
                    // Show it through a LUT whose register nobody reads
                    let p = p as usize;
                    let s = st.slots[p];
                    if s.ff {
                        st.slots[p] = Slot { label: s.label + 1, relay: true, ff: false };
                        let m = (p + n - 1 - rng.below(4)) % n;
                        self.put(st, e, m, s, rng);
                    } else {
                        let m = (p + 1 + rng.below(3)) % n;
                        self.put(st, e, m, s, rng);
                    }
                }
                Bad::Loop => self.wire(st, e, None, rng),
            }
            return;
        }
        let a = rng.below(n);
        if rng.chance(style.runs) {
            return self.move_run(st, a, rng);
        }
        match rng.below(12) {
            0..3 => st.slots.swap(a, rng.below(n)),
            3..5 => st.slots.swap(a, (a + 1 + rng.below(4)) % n),
            5 => {
                let s = st.slots[rng.below(n)];
                self.put(st, e, a, s, rng)
            }
            6 => st.slots[a].ff = !st.slots[a].ff,
            7 if st.slots[a].label != NONE => st.slots[a] = self.retime(st.slots[a], rng),
            8 if st.slots[a].label != NONE => {
                let ff = st.slots[a].ff;
                st.slots[a] = self.maker(st.slots[a].label, ff, rng)
            }
            9 if self.f.outside.is_some() => st.lines[a / GROUP].swap(rng.below(LINES), rng.below(LINES)),
            9 => self.swap_ui(st, rng.below(N_UI), rng),
            10 if !self.free_out.is_empty() => {
                let o = self.free_out[rng.below(self.free_out.len())];
                self.move_output(st, o, rng)
            }
            _ if self.jumpers > 0 => self.wire(st, e, None, rng),
            _ => st.slots[a] = EMPTY,
        }
    }

    /// Move a run of CLBs together, in time or along the chain: what fits inside the run still fits.
    fn move_run(&self, st: &mut State, a: usize, rng: &mut Rng) {
        let n = self.f.clbs;
        let most = if rng.chance(50) { 8 } else { n - 2 };
        let len = 2 + rng.below(most);
        if rng.chance(50) {
            let later = rng.chance(50);
            for i in 0..len {
                let s = &mut st.slots[(a + i) % n];
                if s.label == NONE {
                    continue;
                }
                let (sig, delay) = ((s.label >> 8) as usize, (s.label & 0xFF) as usize);
                let max = if s.relay { self.latency + self.net.max_age() + 1 } else { self.history.limit[sig] };
                if later && delay < max.min(250) {
                    s.label += 1;
                } else if !later && delay > 0 {
                    s.label -= 1;
                }
            }
        } else {
            // Slide it by a whole group, or by less, over the CLBs next to it
            let by = if rng.chance(60) { GROUP } else { 1 + rng.below(3) };
            let len = len.min(n - by);
            let old = st.slots;
            let forward = rng.chance(50);
            for i in 0..len + by {
                let from = if forward { (i + len) % (len + by) } else { (i + by) % (len + by) };
                st.slots[(a + i) % n] = old[(a + from) % n];
            }
        }
    }

    /// Give a free output another pin, trading places if it is taken.
    fn move_output(&self, st: &mut State, o: usize, rng: &mut Rng) {
        let want = self.wanted[o];
        let carries = |p: &usize| {
            let (m, register) = self.f.pins[*p];
            let s = st.slots[m as usize];
            s.label != NONE && self.same(s.label + (s.ff || register) as u16, want)
        };
        let good: Vec<usize> = (0..N_PIN).filter(carries).collect();
        let to = if !good.is_empty() && rng.chance(70) { good[rng.below(good.len())] } else { rng.below(N_PIN) } as u8;
        match st.out[..self.wanted.len()].iter().position(|&p| p == to) {
            Some(other) if self.free_out.contains(&other) => st.out.swap(o, other),
            Some(_) => {}
            None => st.out[o] = to,
        }
    }

    /// Change a wire from an output pin to an input pin, to carry `want` if given.
    fn wire(&self, st: &mut State, e: &Eval, want: Option<Label>, rng: &mut Rng) {
        let wires: Vec<usize> = (0..N_UI).filter(|&k| st.ui[k] != FREE && st.ui[k] >= WIRE).collect();
        let free: Vec<usize> = (0..N_UI).filter(|&k| st.ui[k] == FREE).collect();
        let k = if wires.len() < self.jumpers && !free.is_empty() && (wires.is_empty() || rng.chance(60)) {
            free[rng.below(free.len())]
        } else if !wires.is_empty() {
            wires[rng.below(wires.len())]
        } else {
            return;
        };
        let Some(want) = want else {
            // Drop it, or try another input of the LUTs
            if rng.chance(30) {
                st.ui[k] = FREE
            } else {
                self.swap_ui(st, k, rng)
            }
            return;
        };
        let carries = |p: &usize| {
            let s = st.slots[pin_clb(*p)];
            s.label != NONE && s.label + s.ff as u16 == want
        };
        let good: Vec<usize> = (0..N_PIN - 1).filter(carries).collect();
        let pin = if !good.is_empty() && rng.chance(80) {
            good[rng.below(good.len())]
        } else {
            let pin = rng.below(N_PIN - 1);
            let s =
                if want & 0xFF > 0 && rng.chance(60) { self.maker(want - 1, true, rng) } else { self.maker(want, false, rng) };
            self.put(st, e, pin_clb(pin), s, rng);
            pin
        };
        st.ui[k] = WIRE + pin as u8;
    }

    /// One annealing run. Returns a finished placement or the number of open connections.
    fn anneal(&self, rng: &mut Rng, steps: usize, stop: &dyn Fn() -> bool) -> Result<State, usize> {
        let mut st = self.start(rng);
        let mut e = self.eval(&st);
        let mut least = usize::MAX;
        let (hot, cold) = (18.0f32, 2.0f32);
        let style = STYLES[rng.below(STYLES.len())];
        for i in 0..steps {
            if e.n_bad == 0 {
                return Ok(self.polish(st, style, rng));
            }
            if i % 1024 == 0 && stop() {
                break;
            }
            let t = hot * (cold / hot).powf(i as f32 / steps as f32);
            let mut new = st;
            self.propose(&mut new, &e, style, rng);
            let ne = self.eval(&new);
            let up = ne.cost - e.cost;
            if up <= 0 || rng.unit() < (-up as f32 / t).exp() {
                (st, e) = (new, ne);
                least = least.min(e.n_bad);
            }
        }
        if e.n_bad == 0 { Ok(self.polish(st, style, rng)) } else { Err(least) }
    }

    /// Use fewer CLBs, without breaking anything.
    fn polish(&self, mut st: State, style: Style, rng: &mut Rng) -> State {
        let mut e = self.eval(&st);
        for _ in 0..20_000 {
            let mut new = st;
            self.propose(&mut new, &e, style, rng);
            let ne = self.eval(&new);
            if ne.n_bad == 0 && ne.cost <= e.cost {
                (st, e) = (new, ne);
            }
        }
        st
    }

    /// Turn a finished search state into a configuration.
    fn finish(&self, st: &State) -> Placement {
        let e = self.eval(st);
        let live = |p: usize| e.live >> p & 1 == 1;
        let inverted: Vec<bool> =
            (0..N).map(|p| live(p) && e.regs >> p & 1 == 1 && self.starts_high(st.slots[p].label)).collect();
        let tap = |l: Label| Tap { sig: (l >> 8) as usize, age: (l & 0xFF) as usize };
        let mut bits = Bitstream::default();
        let mut uses = vec![None; N];
        for p in (0..N).filter(|&p| live(p)) {
            let s = st.slots[p];
            let picks = &e.picks[p][..e.n_picks[p] as usize];
            let mut want = [(NONE, false); K];
            let n = self.slot_fanins(s, &mut want);
            debug_assert_eq!(n, picks.len());
            let c = &mut bits.0[p];
            c.ff = s.ff;
            for idx in 0..16u16 {
                let mut ins = [false; K];
                for k in picks {
                    let flip = (k.from as usize) < N && inverted[k.from as usize];
                    ins[k.fanin as usize] = (idx >> k.j & 1 == 1) != flip;
                }
                let value = if s.relay { ins[0] } else { self.net.nodes[(s.label >> 8) as usize].eval(ins[..n].iter().copied()) };
                c.lut |= ((value != inverted[p]) as u16) << idx;
            }
            for k in picks {
                c.sel[k.j as usize] = k.sel;
            }
            let mut inputs: Vec<(usize, Tap)> = picks.iter().map(|k| (k.j as usize, tap(want[k.fanin as usize].0))).collect();
            inputs.sort();
            uses[p] = Some(Use { tap: tap(s.label), relay: s.relay, inverted: inverted[p], inputs });
        }
        let used_ui: u8 = (0..if self.f.outside.is_some() { 0 } else { N })
            .flat_map(|p| e.picks[p][..e.n_picks[p] as usize].iter().filter(|k| k.sel < 2).map(|k| 1u8 << (2 * k.j + k.sel)))
            .fold(0, |a, b| a | b);
        let jumpers = (0..N_UI)
            .filter(|&k| st.ui[k] != FREE && st.ui[k] >= WIRE && used_ui >> k & 1 == 1)
            .map(|k| Jumper { pin: (st.ui[k] - WIRE) as usize, ui: k })
            .collect();
        let from = |o: &Outside, g: usize, l: usize| match e.lines[g][l] {
            NOT_ASKED | NOWHERE => None,
            m if (m as usize) < N && o.registered => Some(Source::Q(m as usize)),
            m if (m as usize) < N => Some(Source::Out(m as usize)),
            _ => {
                let input = (st.lines[g][l] >> 8) as usize - self.v;
                st.ui.iter().position(|&c| c as usize == input).map(Source::Ui)
            }
        };
        let fuzzy = |n: usize| self.fanins[n].iter().any(|f| f.2);
        let mut sure = vec![true; self.net.outputs.len()];
        for (o, out) in self.net.outputs.iter().enumerate() {
            let (mut seen, mut todo) = (vec![false; self.v], vec![out.tap.sig]);
            while let Some(s) = todo.pop() {
                if s < self.v && !std::mem::replace(&mut seen[s], true) {
                    sure[o] &= !fuzzy(s);
                    todo.extend(self.fanins[s].iter().map(|f| f.0));
                }
            }
        }
        Placement {
            net: self.net.clone(),
            fabric: self.f.clone(),
            bits,
            lines: match &self.f.outside {
                None => vec![],
                Some(o) => (0..self.f.clbs / GROUP).map(|g| std::array::from_fn(|l| from(o, g, l))).collect(),
            },
            jumpers,
            latency: self.latency,
            uses,
            input_pins: (0..self.net.inputs.len()).map(|i| st.ui.iter().position(|&c| c as usize == i).unwrap()).collect(),
            output_pins: st.out[..self.net.outputs.len()].iter().map(|&p| p as usize).collect(),
            seconds: 0.0,
            history: self.history.value.clone(),
            sure,
        }
    }
}

/// Match fanins to LUT inputs, as many as possible. `choice[i]` is the input of fanin `i`, or `K`.
fn assign(opts: &[[(u8, u8); K]; K], n: usize, choice: &mut [usize; K]) {
    fn go(
        opts: &[[(u8, u8); K]; K],
        n: usize,
        i: usize,
        used: u8,
        hits: usize,
        cur: &mut [usize; K],
        best: &mut (usize, [usize; K]),
    ) {
        if i == n {
            if hits > best.0 {
                *best = (hits, *cur);
            }
            return;
        }
        if best.0 == n || hits + n - i <= best.0 {
            return;
        }
        for j in 0..K {
            if opts[i][j] != (0, 0xFF) && used >> j & 1 == 0 {
                cur[i] = j;
                go(opts, n, i + 1, used | 1 << j, hits + 1, cur, best);
            }
        }
        cur[i] = K;
        go(opts, n, i + 1, used, hits, cur, best);
    }
    let mut best = (0, [K; K]);
    go(opts, n, 0, 0, 0, &mut [K; K], &mut best);
    *choice = best.1;
}

// ---------------------------------------------------------------------------------------------------------------------
// Driver
// ---------------------------------------------------------------------------------------------------------------------

/// Clocks a signal needs to go once round the chain: every group boundary takes a register.
pub const RING: usize = N.div_ceil(GROUP);

/// Place a design, given one or more netlists of it. Prefers no wires outside the chip, then little latency.
pub fn place(netlists: &[Netlist], options: &Options, progress: &Progress) -> Result<Placement, String> {
    place_on(&Fabric::chip(), netlists, options, progress)
}

/// The same for any fabric.
pub fn place_on(fabric: &Fabric, netlists: &[Netlist], options: &Options, progress: &Progress) -> Result<Placement, String> {
    let start = Instant::now();
    let small: Vec<&Netlist> = netlists.iter().filter(|n| n.nodes.len() <= fabric.clbs).collect();
    let Some(best) = small.first() else {
        let least = netlists.iter().map(|n| n.nodes.len()).min().unwrap_or(0);
        return Err(format!("the design needs {least} LUTs, and the chip has {}", fabric.clbs));
    };
    for n in &small {
        n.order()?;
    }
    // Wires between the groups can take a signal back, so that needs no wire outside the chip
    let back = fabric.outside.is_some();
    let loops: Vec<_> = small.iter().map(|n| if back { None } else { history::needs_feedback(n, RING) }).collect();
    let inputs = best.inputs.len();
    let max_jumpers = if back { 0 } else { options.max_jumpers.min(N_UI - inputs) };
    if let Some((a, b)) = loops[0].filter(|_| loops.iter().all(Option::is_some) && max_jumpers == 0) {
        let name = |t: Tap| best.name(Tap { age: 1, ..t });
        let why = if a.sig == b.sig {
            format!("{} depends on its own older value", name(a))
        } else {
            format!("{} and {} depend on each other", name(a), name(b))
        };
        let fix = if options.max_jumpers == 0 {
            "Allow jumper wires to make this fit"
        } else {
            "A jumper wire would solve it, but the design uses all 8 input pins"
        };
        return Err(format!("{why}, and signals only run forward along the chain of CLBs. {fix}"));
    }
    let pasts: Vec<Mutex<Option<std::sync::Arc<History>>>> = small.iter().map(|_| Mutex::new(None)).collect();
    let past = |i: usize| {
        let mut p = pasts[i].lock().unwrap();
        p.get_or_insert_with(|| {
            let depth = options.max_latency + small[i].max_age().min(8) + 1;
            history::solve(small[i], depth).into()
        })
        .clone()
    };

    // Rank of a result: wires first, then latency. Most of the effort goes to the fewest wires; the other threads look
    // for something to fall back on
    type Best = Option<((usize, usize), usize, Placement)>;
    let found: Mutex<Best> = Mutex::new(None);
    let fewest = loops.iter().map(|l| l.is_some() as usize).min().unwrap_or(0);
    let budget = Duration::from_secs_f32(options.seconds);
    let deadline = Mutex::new(start + budget);
    let threads = std::thread::available_parallelism().map(|n| n.get()).unwrap_or(4).saturating_sub(2).clamp(1, 24);
    std::thread::scope(|s| {
        for t in 0..threads {
            let (found, deadline, small, loops, past) = (&found, &deadline, &small, &loops, &past);
            s.spawn(move || {
                let mut rng = Rng(0x9E3779B97F4A7C15u64.wrapping_mul(t as u64 * 2 + 1));
                for _ in 0..8 {
                    rng.next();
                }
                let late = || progress.cancel.load(Relaxed) || Instant::now() >= *deadline.lock().unwrap();
                for round in 0.. {
                    if late() {
                        break;
                    }
                    let limit = found.lock().unwrap().as_ref().map(|b| b.0);
                    // Which netlist, how many wires and how much latency to try now
                    let i = if rng.chance(30) { 0 } else { rng.below(small.len()) };
                    let first = loops[i].is_some() as usize;
                    let mut wires = first;
                    if max_jumpers > first && rng.chance(if first == 1 { 60 } else { 30 }) {
                        wires += 1 + rng.below(max_jumpers - first);
                    }
                    let mut latency = if rng.chance(30) { 0 } else { rng.below(options.max_latency + 1) };
                    if let Some((w, l)) = limit {
                        // Only look for something better
                        if (fewest, 0) >= (w, l) {
                            break;
                        }
                        wires = wires.min(w);
                        if wires == w && l == 0 {
                            wires -= 1;
                        } else if wires == w {
                            latency = latency.min(l - 1);
                        }
                    }
                    if wires < first || wires > max_jumpers {
                        continue;
                    }
                    let history = past(i);
                    let problem = Problem::new(fabric, small[i], &history, latency, wires);
                    let rank = (wires, latency);
                    let beaten = || late() || found.lock().unwrap().as_ref().is_some_and(|b| b.0 <= rank);
                    let steps = 60_000 << (round / 4).min(3);
                    let result = problem.anneal(&mut rng, steps, &beaten);
                    progress.runs.fetch_add(1, Relaxed);
                    match result {
                        Err(open) => drop(
                            progress
                                .open
                                .try_update(Relaxed, Relaxed, |o| (o == 0 || open as u64 + 1 < o).then_some(open as u64 + 1)),
                        ),
                        Ok(st) => {
                            let p = problem.finish(&st);
                            let rank = (p.jumpers.len(), latency);
                            progress.open.store(1, Relaxed);
                            let mut f = found.lock().unwrap();
                            if f.as_ref().is_none_or(|b| (rank, p.used()) < (b.0, b.1)) {
                                // Look on for something better: longer if wires might be avoided
                                let share = if rank.0 > fewest { 0.18 } else { 0.1 };
                                let more = start.elapsed().mul_f32(0.7).max(budget.mul_f32(share));
                                let mut d = deadline.lock().unwrap();
                                *d = (*d).min(Instant::now() + more);
                                *f = Some((rank, p.used(), p));
                            }
                        }
                    }
                }
            });
        }
    });
    // If it is stopped after a hit, that one is good enough
    match found.into_inner().unwrap() {
        Some((_, _, mut p)) => {
            p.seconds = start.elapsed().as_secs_f32();
            p.verify(4000)?;
            Ok(p)
        }
        None if progress.cancel.load(Relaxed) => Err("stopped before a placement was found".into()),
        None => {
            let open = progress.open.load(Relaxed).saturating_sub(1);
            let fixed = best.inputs.iter().any(|i| i.pin.is_some()) || best.outputs.iter().any(|o| o.pin.is_some());
            if fixed && !back && options.seconds > 4.0 {
                let free: Vec<Netlist> = netlists.iter().map(Netlist::without_pins).collect();
                let quick = Options { seconds: options.seconds.min(16.0) / 4.0, ..*options };
                if place_on(fabric, &free, &quick, progress).is_ok() {
                    return Err("the design fits the chip, but not with these pins: let the tool choose them. (Input pins \
                                ui_in[0] and [1] share one LUT input, as do [2] and [3], [4] and [5], [6] and [7], and each \
                                output pin belongs to one CLB)"
                        .into());
                }
            }
            let tip = match () {
                _ if !back && options.max_jumpers == 0 && inputs < N_UI => " Allowing jumper wires may help.",
                _ if options.max_latency < 4 => " Allowing more latency may help.",
                _ => " Try fewer signals that depend on each other, or fewer bits.",
            };
            Err(format!(
                "no placement found for {} LUTs in {:.0} s: at best {open} connection{} could not be made.{tip}",
                best.nodes.len(),
                start.elapsed().as_secs_f32(),
                if open == 1 { "" } else { "s" }
            ))
        }
    }
}

impl Placement {
    /// What a LUT input is connected to.
    pub fn source(&self, n: usize, j: usize) -> Source {
        match (self.bits.0[n].sel[j], &self.fabric.outside) {
            (h @ 0..2, None) => Source::Ui(2 * j + h as usize),
            // Unused lines show pin 0
            (h @ 0..2, Some(o)) => self.lines[n / GROUP][o.lines[j][h as usize]].unwrap_or(Source::Ui(0)),
            (2, _) if same_group(n, j + 1) => Source::Out(self.fabric.near[n][j] as usize),
            (2, _) => Source::Q(self.fabric.near[n][j] as usize),
            _ => Source::Q(self.fabric.far[n][j] as usize),
        }
    }

    /// The longest path that a signal has to run through in one clock: in LUTs, and in wires between groups or outside
    /// the chip among them.
    pub fn longest_path(&self) -> (usize, usize) {
        let mut best = [(0, 0); N];
        // A path without loops is settled after one round per CLB
        for _ in 0..N {
            let before = best;
            for (n, u) in self.uses.iter().enumerate().filter_map(|(n, u)| Some((n, u.as_ref()?))) {
                let from = u.inputs.iter().map(|&(j, _)| {
                    let (m, wire) = match self.source(n, j) {
                        Source::Out(m) => (m, (self.bits.0[n].sel[j] < 2) as usize),
                        Source::Ui(i) => match self.jumpers.iter().find(|w| w.ui == i) {
                            Some(w) => (self.fabric.pins[w.pin].0 as usize, 1),
                            None => return (0, 0),
                        },
                        Source::Q(_) => return (0, 0),
                    };
                    if self.bits.0[m].ff { (0, wire) } else { (best[m].0, best[m].1 + wire) }
                });
                let longest = from.max().unwrap_or((0, 0));
                best[n] = (longest.0 + 1, longest.1);
            }
            if best == before {
                break;
            }
        }
        best.into_iter().max().unwrap()
    }

    pub fn sim(&self) -> Sim {
        let Some(o) = &self.fabric.outside else { return Sim::new(&self.bits, self.jumpers.clone()) };
        let from = |n: usize, j: usize| if n < self.fabric.clbs { self.source(n, j) } else { Source::Ui(0) };
        Sim::wired(&self.bits, &self.fabric, &from, if o.registered { 1 } else { 1 + o.exports.len() })
    }

    /// `ui_in` for the given values of the design's inputs.
    pub fn ui(&self, inputs: &[bool]) -> u8 {
        self.input_pins.iter().zip(inputs).fold(0, |ui, (&p, &v)| ui | (v as u8) << p)
    }

    /// Run the configured fabric next to the netlist, with random inputs, and compare every output on every clock.
    pub fn verify(&self, clocks: usize) -> Result<(), String> {
        let mut rng = Rng(0x1234_5678_9ABC_DEF1);
        // Outputs behind a rarely changing input get this long to settle
        let settle = self.latency + self.net.max_age() + 2 * RING;
        for round in 0..8 {
            let mut sim = self.sim();
            let mut net = NetSim::new(&self.net, &self.history);
            let mut late = std::collections::VecDeque::new();
            let mut inputs: Vec<bool> = self.net.inputs.iter().map(|_| rng.chance(50)).collect();
            for t in 0..clocks / 8 {
                for (v, i) in inputs.iter_mut().zip(&self.net.inputs) {
                    // Rounds differ in how often inputs change
                    if !i.is_static && rng.below(1 << (round % 4)) == 0 {
                        *v = rng.chance(50);
                    }
                }
                late.push_back(net.step(&inputs));
                let ui = self.ui(&inputs);
                let pins = sim.eval(ui).pins;
                if t >= self.latency {
                    let want = late.pop_front().unwrap();
                    for (o, out) in self.net.outputs.iter().enumerate() {
                        let got = pins >> self.output_pins[o] & 1 == 1;
                        if got != want[o] && (self.sure[o] || t >= settle) {
                            return Err(format!("internal error: {} is wrong at clock {t} after placement", out.name));
                        }
                    }
                }
                sim.clock(ui);
            }
        }
        Ok(())
    }
}
