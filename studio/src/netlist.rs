//! The design between synthesis and placement: LUTs, and how many clocks old each value they use is.
//!
//! Flip-flops are not nodes here. A register is just "the value of signal `sig`, `age` clocks ago", because that is how
//! the placer uses the fabric: every CLB has a register behind its LUT, and any CLB can pass a signal on.

use serde_json::Value;
use std::collections::{BTreeMap, HashMap};

/// The value of a signal some clocks ago. Signals are numbered nodes first, then inputs.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub struct Tap {
    pub sig: usize,
    pub age: usize,
}

/// One LUT.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Node {
    /// Truth table over `fanins`, the first one being bit 0 of the index.
    pub lut: u16,
    pub fanins: Vec<Tap>,
}

impl Node {
    pub fn eval(&self, inputs: impl Iterator<Item = bool>) -> bool {
        self.lut >> inputs.enumerate().fold(0, |i, (b, v)| i | (v as u16) << b) & 1 == 1
    }
}

#[derive(Clone, Debug)]
pub struct Input {
    /// Port bit, such as `duty[3]`.
    pub name: String,
    /// Fixed input pin, or let the placer choose.
    pub pin: Option<usize>,
    /// Promised by the user to change rarely, so an old value is as good as a new one.
    pub is_static: bool,
}

#[derive(Clone, Debug)]
pub struct Output {
    pub name: String,
    pub pin: Option<usize>,
    pub tap: Tap,
}

#[derive(Clone, Debug, Default)]
pub struct Netlist {
    pub nodes: Vec<Node>,
    pub inputs: Vec<Input>,
    pub outputs: Vec<Output>,
    /// `init[sig][k]` is the value `k + 1` clocks before the first one, i.e. the reset value of the register that holds
    /// it. `None` where the design does not say.
    pub init: Vec<Vec<Option<bool>>>,
    /// Names from the source. Age 0 is a LUT output, age 1 the register behind it.
    pub names: HashMap<Tap, String>,
    /// Flip-flops in the design, before placement.
    pub registers: usize,
    /// Registers without a reset value.
    pub unreset: Vec<String>,
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum Driver<'a> {
    Input(usize),
    Lut(&'a str),
    Dff(&'a str),
}

/// A resolved bit: a constant or a tap.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum Bit {
    Const(bool),
    Tap(Tap),
}

/// How the ports of the design are used; filled in by `synth`.
#[derive(Clone, Debug, Default)]
pub struct PortSettings {
    /// Pin of a port bit, by its name (`ui_in[0]`).
    pub pins: BTreeMap<String, usize>,
    /// Ports that rarely change.
    pub static_ports: Vec<String>,
    /// Output bits that are switched off in the design and need no pin.
    pub skip: Vec<String>,
}

struct Builder<'a> {
    cells: &'a serde_json::Map<String, Value>,
    drivers: HashMap<u64, Driver<'a>>,
    init: HashMap<u64, bool>,
    names: HashMap<u64, String>,
    net: Netlist,
    n_inputs: usize,
    /// Node of each LUT cell, and the cells whose inputs still have to be looked up.
    luts: HashMap<&'a str, usize>,
    todo: Vec<&'a str>,
    dffs: HashMap<&'a str, Option<Bit>>,
    /// Registers in a loop without any LUT: their buffer nodes.
    loops: HashMap<&'a str, usize>,
}

/// While building, inputs are numbered from here, as the number of nodes is not known yet.
const INPUT_BASE: usize = 1 << 20;

fn bit_name(port: &str, i: usize, width: usize) -> String {
    if width == 1 { port.into() } else { format!("{port}[{i}]") }
}

impl Netlist {
    /// Read the flattened module written by Yosys, made of `$lut` and `$_DFF_P_` cells.
    pub fn from_yosys(module: &Value, ports: &PortSettings) -> Result<Self, String> {
        let get = |k: &str| module[k].as_object().ok_or_else(|| format!("Yosys output has no {k}"));
        let cells = get("cells")?;
        let mut b = Builder {
            cells,
            drivers: HashMap::new(),
            init: HashMap::new(),
            names: HashMap::new(),
            net: Netlist::default(),
            n_inputs: 0,
            luts: HashMap::new(),
            todo: vec![],
            dffs: HashMap::new(),
            loops: HashMap::new(),
        };
        for (name, c) in cells {
            let (driver, port) = match c["type"].as_str().unwrap_or("") {
                "$lut" => (Driver::Lut(name), "Y"),
                "$_DFF_P_" => (Driver::Dff(name), "Q"),
                t => return Err(format!("the fabric has nothing like a {t} cell ({name})")),
            };
            if let Some(bit) = c["connections"][port][0].as_u64() {
                b.drivers.insert(bit, driver);
            }
        }
        for (name, n) in get("netnames")? {
            let bits = n["bits"].as_array().map(Vec::as_slice).unwrap_or(&[]);
            let init = n["attributes"]["init"].as_str().unwrap_or("");
            for (i, bit) in bits.iter().enumerate() {
                let Some(id) = bit.as_u64() else { continue };
                match init.len().checked_sub(i + 1).map(|p| init.as_bytes()[p]) {
                    Some(b'0') => drop(b.init.insert(id, false)),
                    Some(b'1') => drop(b.init.insert(id, true)),
                    _ => {}
                }
                if n["hide_name"].as_u64() == Some(0) {
                    let full = bit_name(name.strip_prefix("top.").unwrap_or(name), i, bits.len());
                    let rank = |s: &str| (s.matches('.').count(), s.len(), s.to_string());
                    if b.names.get(&id).is_none_or(|old| rank(&full) < rank(old)) {
                        b.names.insert(id, full);
                    }
                }
            }
        }
        let port_bits = |dir: &str| -> Vec<(String, Value)> {
            let mut all = vec![];
            for (name, p) in module["ports"].as_object().into_iter().flatten() {
                if p["direction"] == dir {
                    let bits = p["bits"].as_array().unwrap();
                    all.extend(bits.iter().enumerate().map(|(i, v)| (bit_name(name, i, bits.len()), v.clone())));
                }
            }
            all
        };
        let clocks: Vec<u64> = cells.values().filter_map(|c| c["connections"]["C"][0].as_u64()).collect();
        for (name, bit) in port_bits("input") {
            let Some(id) = bit.as_u64() else { continue };
            if clocks.contains(&id) {
                continue;
            }
            b.drivers.insert(id, Driver::Input(b.net.inputs.len()));
            let port = name.split('[').next().unwrap();
            b.net.inputs.push(Input {
                pin: ports.pins.get(&name).copied(),
                is_static: ports.static_ports.iter().any(|s| s == port || *s == name),
                name,
            });
        }
        b.n_inputs = b.net.inputs.len();
        b.net.init = vec![];
        let mut input_init: Vec<Vec<Option<bool>>> = vec![vec![]; b.n_inputs];
        let mut outputs = vec![];
        for (name, bit) in port_bits("output") {
            if ports.skip.contains(&name) || bit == "x" || bit == "z" {
                continue;
            }
            if let Some(id) = bit.as_u64()
                && !b.drivers.contains_key(&id)
            {
                if clocks.contains(&id) {
                    return Err(format!("output {name} is the clock itself; the fabric cannot send the clock to a pin"));
                }
                continue; // undriven
            }
            let tap = match b.bit(&bit, &mut input_init)? {
                Bit::Tap(t) => t,
                Bit::Const(v) => Tap { sig: b.node(if v { 0xFFFF } else { 0 }, vec![]), age: 0 },
            };
            outputs.push(Output { pin: ports.pins.get(&name).copied(), name, tap });
        }
        while let Some(cell) = b.todo.pop() {
            b.fill_lut(cell, &mut input_init)?;
        }
        let mut net = b.net;
        net.outputs = outputs;
        net.registers = cells.values().filter(|c| c["type"] == "$_DFF_P_").count();
        // Number the inputs after the nodes
        let v = net.nodes.len();
        let fix = |t: &mut Tap| {
            if t.sig >= INPUT_BASE {
                t.sig = t.sig - INPUT_BASE + v
            }
        };
        net.nodes.iter_mut().flat_map(|n| &mut n.fanins).for_each(fix);
        net.outputs.iter_mut().for_each(|o| fix(&mut o.tap));
        net.names = net
            .names
            .into_iter()
            .map(|(mut t, s)| {
                fix(&mut t);
                (t, s)
            })
            .collect();
        net.init.extend(input_init);
        net.bypass_buffers();
        net.drop_unused();
        net.unreset.sort();
        net.unreset.dedup();
        Ok(net)
    }

    pub fn is_input(&self, sig: usize) -> bool {
        sig >= self.nodes.len()
    }

    pub fn n_signals(&self) -> usize {
        self.nodes.len() + self.inputs.len()
    }

    /// The same design with every pin left to the placer.
    pub fn without_pins(&self) -> Self {
        let mut net = self.clone();
        net.inputs.iter_mut().for_each(|i| i.pin = None);
        net.outputs.iter_mut().for_each(|o| o.pin = None);
        net
    }

    /// Every use of a signal, by nodes and outputs.
    pub fn taps(&self) -> impl Iterator<Item = Tap> + '_ {
        self.nodes.iter().flat_map(|n| n.fanins.iter().copied()).chain(self.outputs.iter().map(|o| o.tap))
    }

    /// The oldest value of any signal that the design uses.
    pub fn max_age(&self) -> usize {
        self.taps().map(|t| t.age).max().unwrap_or(0)
    }

    pub fn name(&self, t: Tap) -> String {
        if let Some(n) = self.names.get(&t) {
            return n.clone();
        }
        if self.is_input(t.sig) {
            let n = &self.inputs[t.sig - self.nodes.len()].name;
            return if t.age == 0 { n.clone() } else { format!("{n} -{}", t.age) };
        }
        // The youngest register with a name, else the LUT itself
        for age in (0..t.age).rev() {
            if let Some(n) = self.names.get(&Tap { age, ..t }) {
                return format!("{n} -{}", t.age - age);
            }
        }
        match self.names.get(&Tap { age: t.age + 1, ..t }) {
            Some(n) => format!("next {n}"),
            None if t.age == 0 => format!("n{}", t.sig),
            None => format!("n{} -{}", t.sig, t.age),
        }
    }

    /// Nodes ordered so that each one comes after all it uses in the same clock.
    pub fn order(&self) -> Result<Vec<usize>, String> {
        fn visit(net: &Netlist, n: usize, mark: &mut [u8], order: &mut Vec<usize>) -> Result<(), String> {
            match mark[n] {
                2 => return Ok(()),
                1 => return Err(format!("combinational loop through {}", net.name(Tap { sig: n, age: 0 }))),
                _ => mark[n] = 1,
            }
            for f in net.nodes[n].fanins.iter().filter(|f| f.age == 0 && !net.is_input(f.sig)) {
                visit(net, f.sig, mark, order)?;
            }
            mark[n] = 2;
            order.push(n);
            Ok(())
        }
        let (mut mark, mut order) = (vec![0; self.nodes.len()], vec![]);
        for n in 0..self.nodes.len() {
            visit(self, n, &mut mark, &mut order)?;
        }
        Ok(order)
    }

    /// Look through LUTs that only pass a signal on.
    fn bypass_buffers(&mut self) {
        for n in 0..self.nodes.len() {
            let [from] = self.nodes[n].fanins[..] else { continue };
            // A buffer in a loop of registers, or one with a reset value of its own, has a purpose
            if self.nodes[n].lut != 0xAAAA || from.sig == n || self.init[n].iter().any(Option::is_some) {
                continue;
            }
            let fix = |t: &mut Tap| {
                if t.sig == n {
                    *t = Tap { sig: from.sig, age: from.age + t.age }
                }
            };
            self.nodes.iter_mut().flat_map(|n| &mut n.fanins).for_each(fix);
            self.outputs.iter_mut().for_each(|o| fix(&mut o.tap));
            for i in 0..self.nodes.len() {
                self.merge_inputs(i);
            }
        }
    }

    /// Two inputs of a LUT may have become the same signal.
    fn merge_inputs(&mut self, n: usize) {
        let node = &mut self.nodes[n];
        let mut taps = node.fanins.clone();
        taps.sort();
        taps.dedup();
        if taps.len() == node.fanins.len() {
            return;
        }
        let old = node.clone();
        let index: Vec<usize> = old.fanins.iter().map(|f| taps.iter().position(|t| t == f).unwrap()).collect();
        node.lut = (0..16u16).fold(0, |l, i| l | (old.eval(index.iter().map(|&k| i >> k & 1 == 1)) as u16) << i);
        node.fanins = taps;
    }

    /// Remove nodes that no output depends on.
    fn drop_unused(&mut self) {
        let v = self.nodes.len();
        let mut used = vec![false; v];
        let mut todo: Vec<usize> = self.outputs.iter().map(|o| o.tap.sig).collect();
        while let Some(s) = todo.pop() {
            if s < v && !std::mem::replace(&mut used[s], true) {
                todo.extend(self.nodes[s].fanins.iter().map(|f| f.sig));
            }
        }
        let mut new = vec![usize::MAX; self.n_signals()];
        let mut next = 0;
        for s in 0..self.n_signals() {
            if s >= v || used[s] {
                new[s] = next;
                next += 1;
            }
        }
        let keep = |s: usize| new[s] != usize::MAX;
        self.names = std::mem::take(&mut self.names).into_iter().filter(|(t, _)| keep(t.sig)).collect();
        self.names = std::mem::take(&mut self.names).into_iter().map(|(t, n)| (Tap { sig: new[t.sig], ..t }, n)).collect();
        let mut s = 0;
        self.init.retain(|_| {
            s += 1;
            keep(s - 1)
        });
        s = 0;
        self.nodes.retain(|_| {
            s += 1;
            keep(s - 1)
        });
        self.nodes.iter_mut().flat_map(|n| &mut n.fanins).for_each(|f| f.sig = new[f.sig]);
        self.outputs.iter_mut().for_each(|o| o.tap.sig = new[o.tap.sig]);
    }
}

impl<'a> Builder<'a> {
    fn node(&mut self, lut: u16, fanins: Vec<Tap>) -> usize {
        self.net.nodes.push(Node { lut, fanins });
        self.net.init.push(vec![]);
        self.net.nodes.len() - 1
    }

    fn bit(&mut self, bit: &Value, input_init: &mut Vec<Vec<Option<bool>>>) -> Result<Bit, String> {
        let Some(id) = bit.as_u64() else { return Ok(Bit::Const(bit == "1")) }; // undefined bits become 0
        let Some(&driver) = self.drivers.get(&id) else { return Ok(Bit::Const(false)) };
        let name = self.names.get(&id).cloned();
        let tap = match driver {
            Driver::Input(i) => Tap { sig: INPUT_BASE + i, age: 0 },
            Driver::Lut(cell) => Tap { sig: self.lut(cell), age: 0 },
            Driver::Dff(cell) => match self.dff(cell, id, input_init)? {
                Bit::Tap(t) => t,
                c => return Ok(c),
            },
        };
        if let Some(n) = name {
            self.net.names.entry(tap).or_insert(n);
        }
        Ok(Bit::Tap(tap))
    }

    /// The node of a LUT. Its inputs are filled in later, as they may depend on the LUT itself.
    fn lut(&mut self, cell: &'a str) -> usize {
        if let Some(&n) = self.luts.get(cell) {
            return n;
        }
        let n = self.node(0, vec![]);
        self.luts.insert(cell, n);
        self.todo.push(cell);
        n
    }

    fn fill_lut(&mut self, cell: &'a str, input_init: &mut Vec<Vec<Option<bool>>>) -> Result<(), String> {
        let c = &self.cells[cell];
        let table = c["parameters"]["LUT"].as_str().ok_or("LUT without a truth table")?.as_bytes();
        let pins = c["connections"]["A"].as_array().ok_or("LUT without inputs")?;
        if pins.len() > 4 {
            return Err(format!("LUT with {} inputs", pins.len()));
        }
        let bits = pins.iter().map(|p| self.bit(p, input_init)).collect::<Result<Vec<_>, _>>()?;
        let mut taps: Vec<Tap> = bits.iter().filter_map(|b| if let Bit::Tap(t) = b { Some(*t) } else { None }).collect();
        taps.sort();
        taps.dedup();
        let value = |idx: usize, taps: &[Tap]| {
            let i = bits.iter().enumerate().fold(0, |i, (k, b)| {
                let v = match b {
                    Bit::Const(v) => *v,
                    Bit::Tap(t) => idx >> taps.iter().position(|x| x == t).unwrap() & 1 == 1,
                };
                i | (v as usize) << k
            });
            table.len().checked_sub(i + 1).is_some_and(|p| table[p] == b'1')
        };
        let mut lut = (0..1 << taps.len()).fold(0u16, |l, i| l | (value(i, &taps) as u16) << i);
        // Drop inputs that make no difference
        let mut k = 0;
        while k < taps.len() {
            let half = |hi: usize| {
                let ins = |i: usize| (i >> k) << (k + 1) | hi << k | i & ((1 << k) - 1);
                (0..1 << (taps.len() - 1)).fold(0u16, |l, i| l | (lut >> ins(i) & 1) << i)
            };
            if half(0) == half(1) {
                lut = half(0);
                taps.remove(k);
            } else {
                k += 1;
            }
        }
        let full = (0..16).fold(0u16, |l, i| l | (lut >> (i & ((1 << taps.len()) - 1)) & 1) << i);
        self.net.nodes[self.luts[cell]] = Node { lut: full, fanins: taps };
        Ok(())
    }

    fn dff(&mut self, cell: &'a str, q: u64, input_init: &mut Vec<Vec<Option<bool>>>) -> Result<Bit, String> {
        match self.dffs.get(cell) {
            Some(Some(b)) => return Ok(*b),
            Some(None) => {
                // Back at a register that is being resolved: a loop of registers only. Put a buffer in it
                let n = self.node(0xAAAA, vec![]);
                self.loops.insert(cell, n);
                return Ok(Bit::Tap(Tap { sig: n, age: 1 }));
            }
            None => drop(self.dffs.insert(cell, None)),
        }
        let init = self.init.get(&q).copied();
        if init.is_none() {
            let name = self.names.get(&q).cloned().unwrap_or_else(|| cell.into());
            self.net.unreset.push(name);
        }
        let d = self.bit(&self.cells[cell]["connections"]["D"][0].clone(), input_init)?;
        let d = match d {
            Bit::Const(v) if init.is_none_or(|i| i == v) => {
                self.dffs.insert(cell, Some(d));
                return Ok(d);
            }
            Bit::Const(v) => Tap { sig: self.node(if v { 0xFFFF } else { 0 }, vec![]), age: 0 },
            Bit::Tap(t) => t,
        };
        let mut tap = Tap { age: d.age + 1, ..d };
        if let Some(&n) = self.loops.get(cell) {
            self.net.nodes[n].fanins = vec![d];
            tap = Tap { sig: n, age: 1 };
        } else {
            // Two registers of the same signal with different reset values: the second needs its own LUT
            let have = self.init_slot(tap, input_init);
            if let (Some(a), Some(b)) = (*have, init)
                && a != b
            {
                tap = Tap { sig: self.node(0xAAAA, vec![d]), age: 1 };
            }
        }
        if init.is_some() {
            *self.init_slot(tap, input_init) = init;
        }
        self.dffs.insert(cell, Some(Bit::Tap(tap)));
        Ok(Bit::Tap(tap))
    }

    fn init_slot<'b>(&'b mut self, t: Tap, input_init: &'b mut [Vec<Option<bool>>]) -> &'b mut Option<bool> {
        let v = if t.sig >= INPUT_BASE { &mut input_init[t.sig - INPUT_BASE] } else { &mut self.net.init[t.sig] };
        if v.len() < t.age {
            v.resize(t.age, None);
        }
        &mut v[t.age - 1]
    }
}

/// Simulates a netlist directly, as the reference for the placed design.
pub struct NetSim<'a> {
    net: &'a Netlist,
    order: Vec<usize>,
    /// `past[sig][k]` is the value `k + 1` clocks ago.
    past: Vec<Vec<bool>>,
}

impl<'a> NetSim<'a> {
    pub fn new(net: &'a Netlist, history: &[Vec<bool>]) -> Self {
        let depth = net.max_age().max(1);
        let past = history.iter().map(|h| (0..depth).map(|k| h.get(k).copied().unwrap_or(false)).collect()).collect();
        Self { net, order: net.order().expect("checked by the placer"), past }
    }

    /// Values of all outputs for the given inputs, then one clock.
    pub fn step(&mut self, inputs: &[bool]) -> Vec<bool> {
        let v = self.net.nodes.len();
        let mut now = vec![false; self.net.n_signals()];
        now[v..].copy_from_slice(inputs);
        let get = |now: &[bool], past: &[Vec<bool>], t: Tap| if t.age == 0 { now[t.sig] } else { past[t.sig][t.age - 1] };
        for &n in &self.order {
            let node = &self.net.nodes[n];
            now[n] = node.eval(node.fanins.iter().map(|&f| get(&now, &self.past, f)));
        }
        let out = self.net.outputs.iter().map(|o| get(&now, &self.past, o.tap)).collect();
        for (p, n) in self.past.iter_mut().zip(now) {
            p.pop();
            p.insert(0, n);
        }
        out
    }
}
