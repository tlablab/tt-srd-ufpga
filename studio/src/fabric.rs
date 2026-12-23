//! The uFPGA fabric: wiring, configuration words and a cycle-accurate simulator.
//!
//! This mirrors `src/tlablab_ufpga_array.sv` and the address map in `src/project.sv`; the tests load bitstreams made
//! here into that Verilog, so a change on either side shows up.

/// Number of CLBs, in one chain.
pub const N: usize = 57;
/// Inputs per LUT.
pub const K: usize = 4;
/// CLBs per group: combinational signals stay inside a group.
pub const GROUP: usize = 4;
/// Rows and columns of the physical grid. CLB `n` is in column `n / ROWS` (0 = right), row `n % ROWS` (0 = bottom).
pub const ROWS: usize = 19;
pub const COLS: usize = 3;
/// Input pins (`ui_in`) and output pins (`uo_out`, then `uio_out`).
pub const N_UI: usize = 8;
pub const N_PIN: usize = 16;
/// `uio_in` value that selects no configuration word.
pub const NO_ADDR: u8 = 0xFF;

/// What a LUT input is connected to.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Source {
    /// Pin `ui_in[i]`.
    Ui(usize),
    /// `out` of a CLB of the same group: its LUT, or its register if `ff` is set.
    Out(usize),
    /// The register of a CLB.
    Q(usize),
}

/// True if CLB `n` sees CLB `n - d` through its combinational output.
pub fn same_group(n: usize, d: usize) -> bool {
    n % GROUP >= d
}

/// The wire behind select value `sel` of LUT input `j` of CLB `n`.
pub fn source(n: usize, j: usize, sel: u8) -> Source {
    match sel {
        0 => Source::Ui(2 * j),
        1 => Source::Ui(2 * j + 1),
        2 if same_group(n, j + 1) => Source::Out(n - 1 - j),
        2 => Source::Q((n + N - 1 - j) % N),
        _ => Source::Q((n + N - j) % N),
    }
}

/// The CLB that drives output pin `p`. Pin 15 shows the register of CLB 56, all others show `out`.
pub fn pin_clb(p: usize) -> usize {
    (4 * p + 3).min(N - 1)
}

/// Name of output pin `p` on the chip.
pub fn pin_name(p: usize) -> String {
    if p < 8 { format!("uo_out[{p}]") } else { format!("uio_out[{}]", p - 8) }
}

/// A fabric as the placer sees it: this chip, or another one that is being studied. Any has the same CLBs in one chain,
/// in groups of [`GROUP`].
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

/// Lines from outside into each group of a fabric with [`Outside`] wires.
pub const LINES: usize = 4;

impl Fabric {
    fn chain(clbs: usize, pins: [(u8, bool); N_PIN], outside: Option<Outside>) -> Self {
        let back = |d: usize| std::array::from_fn(|n| std::array::from_fn(|j| ((n + clbs - (j + d) % clbs) % clbs) as u8));
        Self { clbs, near: back(1), far: back(0), pins, outside }
    }

    /// The chip in this repository.
    pub fn chip() -> Self {
        Self::chain(N, std::array::from_fn(|p| (pin_clb(p) as u8, p == N_PIN - 1)), None)
    }

    /// The idea of clusters that are easy to connect: the same groups of four on the same chain, but instead of the
    /// input pins, their LUT inputs see four lines per group that can carry any input pin or two outputs of any group.
    /// It exists only here, not in silicon.
    pub fn clusters(groups: usize) -> Self {
        Self::study(groups, &[3, 1], false, [[0, 1], [1, 2], [2, 3], [3, 0]])
    }

    /// `clusters` with other details; `exports` are positions in a group.
    pub fn study(groups: usize, exports: &[usize], registered: bool, lines: [[usize; 2]; K]) -> Self {
        assert!((2..=N / GROUP).contains(&groups));
        // The outputs that every group has come first on the pins
        let exports: Vec<usize> = exports.iter().flat_map(|e| (0..groups).map(move |g| GROUP * g + e)).collect();
        let mut shown = exports.clone();
        shown.extend((0..groups * GROUP).filter(|n| !exports.contains(n)));
        let pins = std::array::from_fn(|p| (shown[p % shown.len()] as u8, false));
        Self::chain(groups * GROUP, pins, Some(Outside { exports, registered, lines }))
    }
}

/// Configuration of one CLB.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct Clb {
    /// Truth table: the output is bit `{in3, in2, in1, in0}`.
    pub lut: u16,
    /// Source select of each LUT input, 0 to 3.
    pub sel: [u8; K],
    /// `out` shows the register instead of the LUT.
    pub ff: bool,
}

/// `uio_in` value that selects configuration word `word` of CLB `n`.
pub fn address(n: usize, word: u8) -> u8 {
    let (col, row) = ((n / ROWS) as u8, (n % ROWS) as u8);
    if row < 16 { row << 4 | word << 2 | col } else { col << 6 | (row - 16) << 4 | word << 2 | 3 }
}

impl Clb {
    /// The three (word, data) writes that configure this CLB.
    pub fn words(&self) -> [(u8, u8); 3] {
        let nib = |i: u16| (self.lut >> (4 * i) & 0xF) as u8;
        let mut isel = 0;
        for (j, &s) in self.sel.iter().enumerate() {
            isel |= (s >> 1 | (s & 1) << 1) << (2 * j); // the chip stores each pair of bits swapped
        }
        [(0, nib(2) << 4 | nib(0)), (if self.ff { 3 } else { 1 }, nib(3) << 4 | nib(1)), (2, isel)]
    }
}

/// Configuration of all CLBs.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Bitstream(pub [Clb; N]);

impl Default for Bitstream {
    fn default() -> Self {
        Self([Clb::default(); N])
    }
}

impl Bitstream {
    /// Every configuration write as (`uio_in`, `ui_in`), in the order to send them.
    pub fn writes(&self) -> Vec<(u8, u8)> {
        let clbs = self.0.iter().enumerate();
        clbs.flat_map(|(n, c)| c.words().map(|(word, data)| (address(n, word), data))).collect()
    }

    /// Rebuild the configuration from a list of writes, as the chip would.
    pub fn from_writes(writes: &[(u8, u8)]) -> Result<Self, String> {
        let mut bs = Self::default();
        for &(addr, data) in writes {
            let (n, word) = (0..N)
                .flat_map(|n| (0..4).map(move |w| (n, w)))
                .find(|&(n, w)| address(n, w) == addr)
                .ok_or_else(|| format!("address {addr:02X} selects no CLB"))?;
            let (c, hi, lo) = (&mut bs.0[n], (data >> 4) as u16, (data & 15) as u16);
            match word {
                0 => c.lut = c.lut & 0xF0F0 | hi << 8 | lo,
                2 => {
                    for j in 0..K {
                        let s = data >> (2 * j) & 3;
                        c.sel[j] = s >> 1 | (s & 1) << 1;
                    }
                }
                w => {
                    c.lut = c.lut & 0x0F0F | hi << 12 | lo << 4;
                    c.ff = w == 3;
                }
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
        // Without jumpers one pass is enough: signals only run from lower to higher CLBs. Each jumper can add one.
        let passes = 1 + jumpers.len();
        Self { jumpers, ..Self::wired(bits, &Fabric::chip(), &|n, j| source(n, j, bits.0[n].sel[j]), passes) }
    }

    /// Any fabric, given what each LUT input is connected to.
    pub fn wired(bits: &Bitstream, fabric: &Fabric, from: &dyn Fn(usize, usize) -> Source, passes: usize) -> Self {
        let place = |s: Source| match s {
            Source::Out(m) => m,
            Source::Q(m) => N + m,
            Source::Ui(i) => 2 * N + i,
        } as u8;
        let clb = |n: usize| (std::array::from_fn(|j| place(from(n, j))), bits.0[n].lut, bits.0[n].ff);
        let pin = |(n, q): (u8, bool)| place(if q { Source::Q(n as usize) } else { Source::Out(n as usize) });
        Self { jumpers: vec![], program: std::array::from_fn(clb), pins: fabric.pins.map(pin), passes, q: [false; N] }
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
            if pass == self.passes || if self.jumpers.is_empty() { all == old } else { v.ui == before } {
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
        let mut all: Vec<u8> = (0..N).flat_map(|n| (0..4).map(move |w| address(n, w))).collect();
        all.sort();
        all.dedup();
        assert_eq!(all.len(), 4 * N);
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
        assert_eq!(Bitstream::from_writes(&bs.writes()).unwrap(), bs);
    }
}
