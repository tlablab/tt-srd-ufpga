//! The uFPGA fabric: wiring, configuration words and a cycle-accurate simulator.
//!
//! This mirrors `src/tlablab_ufpga_group.sv` and the address map in `src/project.sv`; the tests load bitstreams made
//! here into that Verilog, so a change on either side shows up.

/// Number of CLBs, in one chain.
pub const N: usize = 20;
/// Inputs per LUT.
pub const K: usize = 4;
/// CLBs per group: inside it, and from the group before, CLBs are wired directly.
pub const GROUP: usize = 4;
pub const GROUPS: usize = N / GROUP;
/// Lines into each group, each with any input pin or any export on it.
pub const LINES: usize = 4;
/// CLBs whose `out` can go on the lines, in the order of the line select values.
pub const EXPORTS: [usize; 2 * GROUPS] = [3, 7, 11, 15, 19, 1, 5, 9, 13, 17];
/// The lines behind select values 0 and 1 of each LUT input.
const LINES_OF: [[usize; 2]; K] = [[0, 1], [1, 2], [2, 3], [3, 0]];
/// Input pins (`ui_in`) and output pins (`uo_out`, then `uio_out`).
pub const N_UI: usize = 8;
pub const N_PIN: usize = 16;
/// `uio_in` value that selects no configuration word.
pub const NO_ADDR: u8 = 0xFF;
/// `uio_in` value that clears the whole configuration.
pub const CLEAR: u8 = 0x80;

/// What a LUT input is connected to.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Source {
    /// Pin `ui_in[i]`.
    Ui(usize),
    /// `out` of a CLB: its LUT, or its register if `ff` is set.
    Out(usize),
    /// The register of a CLB.
    Q(usize),
}

/// True if CLB `n` sees CLB `n - d` through its combinational output.
pub fn same_group(n: usize, d: usize) -> bool {
    n % GROUP >= d
}

/// The CLB that drives output pin `p`, always with its `out`: first the exports, then others.
pub fn pin_clb(p: usize) -> usize {
    if p < EXPORTS.len() { EXPORTS[p] } else { 2 * (p - EXPORTS.len()) }
}

/// Name of output pin `p` on the chip.
pub fn pin_name(p: usize) -> String {
    if p < 8 { format!("uo_out[{p}]") } else { format!("uio_out[{}]", p - 8) }
}

/// The fabric as the placer sees it: CLBs in one chain, in groups of [`GROUP`].
#[derive(Clone, Debug, PartialEq)]
pub struct Fabric {
    /// CLBs in the chain, at most [`N`].
    pub clbs: usize,
    /// The CLB behind select values 2 and 3 of each LUT input.
    pub near: [[u8; K]; N],
    pub far: [[u8; K]; N],
    /// The CLB behind each output pin, and whether the pin shows its register in any case.
    pub pins: [(u8, bool); N_PIN],
    /// Select values 0 and 1 are lines from outside the group, instead of input pins.
    pub outside: Option<Outside>,
}

/// Wires that take signals from any group to any other.
#[derive(Clone, Debug, PartialEq)]
pub struct Outside {
    /// CLBs whose signals leave their group.
    pub exports: Vec<usize>,
    /// What leaves is the register. Otherwise it is `out`, which can be combinational.
    pub registered: bool,
    /// Every group has [`LINES`] lines, each connected to any input pin or any export. LUT input `j` sees two of them.
    pub lines: [[usize; 2]; K],
}

impl Fabric {
    /// The chip in this repository.
    pub fn chip() -> Self {
        let back = |d: usize| std::array::from_fn(|n| std::array::from_fn(|j| ((n + N - (j + d) % N) % N) as u8));
        Self {
            clbs: N,
            near: back(1),
            far: back(0),
            pins: std::array::from_fn(|p| (pin_clb(p) as u8, false)),
            outside: Some(Outside { exports: EXPORTS.to_vec(), registered: false, lines: LINES_OF }),
        }
    }
}

/// Configuration of one CLB.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct Clb {
    /// Truth table: the output is bit `{in3, in2, in1, in0}`.
    pub lut: u16,
    /// Source select of each LUT input, 0 to 3: two lines, the CLBs before, registers. The chip counts from the other
    /// end, so that inputs see registers after a clear.
    pub sel: [u8; K],
    /// `out` shows the register instead of the LUT.
    pub ff: bool,
}

/// Configuration words of a group.
pub const WORDS: usize = 15;

/// `uio_in` value that selects configuration word `word` of group `g`.
pub fn address(g: usize, word: usize) -> u8 {
    (g << 4 | word) as u8
}

/// Configuration of all CLBs, and the select value of each group's lines: 0 to 7 for `ui_in`, then [`EXPORTS`].
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Bitstream(pub [Clb; N], pub [[u8; LINES]; GROUPS]);

impl Default for Bitstream {
    fn default() -> Self {
        Self([Clb { lut: 0, sel: [3; K], ff: false }; N], [[0; LINES]; GROUPS])
    }
}

impl Bitstream {
    /// What input `j` of CLB `n` is connected to.
    pub fn source(&self, n: usize, j: usize) -> Source {
        match self.0[n].sel[j] {
            2 if same_group(n, j + 1) => Source::Out(n - 1 - j),
            2 => Source::Q((n + N - 1 - j) % N),
            3 => Source::Q((n + N - j) % N),
            h => match self.1[n / GROUP][LINES_OF[j][h as usize]] as usize {
                i if i < N_UI => Source::Ui(i),
                i => Source::Out(EXPORTS[i - N_UI]),
            },
        }
    }

    /// The line behind input `j` of CLB `n`, if it uses one.
    pub fn line(&self, n: usize, j: usize) -> Option<usize> {
        LINES_OF[j].get(self.0[n].sel[j] as usize).copied()
    }

    /// The configuration words of group `g`.
    pub fn words(&self, g: usize) -> [u8; WORDS] {
        let mut words = [0; WORDS];
        let mut rest = 0u32;
        for (i, c) in self.0[GROUP * g..][..GROUP].iter().enumerate() {
            [words[3 * i], words[3 * i + 1]] = c.lut.to_le_bytes();
            words[3 * i + 2] = !c.sel.iter().rev().fold(0, |w, s| w << 2 | s);
            rest |= (self.1[g][i] as u32 | (c.ff as u32) << 5) << (6 * i);
        }
        words[3 * GROUP..].copy_from_slice(&rest.to_le_bytes()[..3]);
        words
    }

    /// Every configuration write as (`uio_in`, `ui_in`), in the order to send them: registers and lines, then input
    /// selects, then LUTs. In this order every path that exists on the way is also in the finished configuration, so
    /// that no loop closes in between.
    pub fn writes(&self) -> Vec<(u8, u8)> {
        let all = (0..GROUPS).flat_map(|g| self.words(g).into_iter().enumerate().map(move |(w, x)| (g, w, x)));
        let mut all: Vec<_> = all.collect();
        all.sort_by_key(|&(_, w, _)| if w >= 3 * GROUP { 0 } else if w % 3 == 2 { 1 } else { 2 });
        std::iter::once((CLEAR, 0)).chain(all.into_iter().map(|(g, w, x)| (address(g, w), x))).collect()
    }

    /// Rebuild the configuration from a list of writes, as the chip would.
    pub fn from_writes(writes: &[(u8, u8)]) -> Result<Self, String> {
        if writes.first().is_none_or(|w| w.0 != CLEAR) {
            return Err(format!("the first write must be to {CLEAR:02X}, which clears the configuration"));
        }
        let mut words = [[0u8; WORDS]; GROUPS];
        for &(addr, data) in writes {
            let (g, w) = ((addr >> 4) as usize, (addr & 15) as usize);
            if addr == CLEAR {
                words = Default::default();
            } else if g < GROUPS && w < WORDS {
                words[g][w] |= data; // a write only sets bits
            } else {
                return Err(format!("address {addr:02X} selects no configuration word"));
            }
        }
        let mut bs = Self::default();
        for (g, words) in words.iter().enumerate() {
            let rest = u32::from_le_bytes([words[12], words[13], words[14], 0]);
            for i in 0..GROUP {
                bs.0[GROUP * g + i] = Clb {
                    lut: u16::from_le_bytes([words[3 * i], words[3 * i + 1]]),
                    sel: std::array::from_fn(|j| !words[3 * i + 2] >> (2 * j) & 3),
                    ff: rest >> (6 * i + 5) & 1 == 1,
                };
                let line = (rest >> (6 * i) & 31) as u8;
                // The chip looks only at the lowest bit from 16 on
                bs.1[g][i] = if line < 16 { line } else { 16 | line & 1 };
            }
        }
        Ok(bs)
    }
}

/// A wire outside the chip, from an output pin to an input pin.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Jumper {
    pub pin: usize,
    pub ui: usize,
}

/// All signal values at one moment.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Values {
    /// `ui_in`, including the pins that are driven by jumpers.
    pub ui: u8,
    /// Output pins, `uo_out` in bits 7..0 and `uio_out` in bits 15..8.
    pub pins: u16,
    /// LUT input values of each CLB, `{in3, in2, in1, in0}`.
    pub idx: [u8; N],
    pub lut: [bool; N],
    pub out: [bool; N],
    pub q: [bool; N],
}

/// Cycle-accurate simulation of a configured chip.
#[derive(Clone, Debug)]
pub struct Sim {
    jumpers: Vec<Jumper>,
    /// For each CLB: where its LUT inputs are in the list of all signals (`out`, `q`, `ui`), its LUT, and `ff`.
    program: [([u8; K], u16, bool); N],
    /// Where the output pins are in the same list.
    pins: [u8; N_PIN],
    /// How often signals may have to run through the chain until all of them have settled.
    passes: usize,
    pub q: [bool; N],
}

impl Sim {
    pub fn new(bits: &Bitstream, jumpers: Vec<Jumper>) -> Self {
        let place = |s: Source| match s {
            Source::Out(m) => m,
            Source::Q(m) => N + m,
            Source::Ui(i) => 2 * N + i,
        } as u8;
        let clb = |n: usize| (std::array::from_fn(|j| place(bits.source(n, j))), bits.0[n].lut, bits.0[n].ff);
        // Inside a group, signals only run from lower to higher CLBs, so one pass is enough. Each export or jumper on
        // the way can add one
        let passes = 1 + EXPORTS.len() + jumpers.len();
        Self { jumpers, program: std::array::from_fn(clb), pins: std::array::from_fn(|p| pin_clb(p) as u8), passes, q: [false; N] }
    }

    /// Clear the registers, like a pulse on `rst_n`.
    pub fn reset(&mut self) {
        self.q = [false; N];
    }

    /// Settle the combinational logic for the given pins.
    pub fn eval(&self, ui: u8) -> Values {
        self.eval_from(ui, self.q)
    }

    /// The same for any register values.
    pub fn eval_from(&self, ui: u8, q: [bool; N]) -> Values {
        let mut v = Values { ui, pins: 0, idx: [0; N], lut: [false; N], out: [false; N], q };
        // A power of two, so that no index needs a check
        let mut all = [0u8; 128];
        all[N..2 * N].iter_mut().zip(q).for_each(|(a, q)| *a = q as u8);
        for pass in 1..=self.passes {
            let old = all;
            (0..N_UI).for_each(|i| all[2 * N + i] = v.ui >> i & 1);
            for (n, (from, lut, ff)) in self.program.iter().enumerate() {
                let get = |j: usize| all[(from[j] & 127) as usize] << j;
                let idx = get(0) | get(1) | get(2) | get(3);
                let bit = (lut >> (idx & 15) & 1) as u8;
                (v.idx[n], v.lut[n]) = (idx, bit == 1);
                all[n] = if *ff { q[n] as u8 } else { bit };
            }
            v.pins = self.pins.iter().enumerate().fold(0, |p, (i, &at)| p | (all[(at & 127) as usize] as u16) << i);
            let before = v.ui;
            for j in &self.jumpers {
                v.ui = (v.ui & !(1 << j.ui)) | (((v.pins >> j.pin & 1) as u8) << j.ui);
            }
            if pass == self.passes || all == old && v.ui == before {
                break;
            }
        }
        (0..N).for_each(|n| v.out[n] = all[n] == 1);
        v
    }

    /// One rising clock edge. Every register takes its LUT's value, also where `ff` is off.
    pub fn clock(&mut self, ui: u8) {
        self.q = self.eval(ui).lut;
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn addresses_are_unique() {
        let mut all: Vec<u8> = Bitstream::default().writes().iter().map(|w| w.0).collect();
        all.sort();
        all.dedup();
        assert_eq!(all.len(), 1 + WORDS * GROUPS);
        assert!(!all.contains(&NO_ADDR));
    }

    #[test]
    fn writes_round_trip() {
        let mut bs = Bitstream::default();
        let mut x = 1u32;
        for c in &mut bs.0 {
            x = x.wrapping_mul(1664525).wrapping_add(1013904223);
            *c = Clb { lut: (x >> 8) as u16, sel: std::array::from_fn(|j| (x >> (24 + 2 * j) & 3) as u8), ff: x & 64 != 0 };
        }
        for (i, line) in bs.1.iter_mut().flatten().enumerate() {
            *line = (i % (N_UI + EXPORTS.len())) as u8;
        }
        assert_eq!(Bitstream::from_writes(&bs.writes()).unwrap(), bs);
    }
}
