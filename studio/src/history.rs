//! Values from before the first clock.
//!
//! The placer may run part of a design a few clocks late. That part then has to start in a state from *before* reset
//! ended: one that turns into the design's reset state just in time. A SAT solver finds such a past, if there is one. A
//! binary counter has one (it wraps around); a state machine that never returns to its reset state does not, and has
//! to run on time.

use crate::netlist::{Netlist, Tap};
use batsat::{BasicSolver, Lit, SolverInterface, lbool};

#[derive(Clone, Debug)]
pub struct History {
    /// `value[sig][k]` is the signal's value at `k + 1` clocks before the first one.
    pub value: Vec<Vec<bool>>,
    /// How many clocks late each node may run.
    pub limit: Vec<usize>,
    /// Nodes that only pass data on towards the outputs: a wrong start washes out.
    pub forward: Vec<bool>,
}

/// Groups of nodes that depend on each other, each after the ones it depends on.
pub fn loops(net: &Netlist) -> Vec<Vec<usize>> {
    struct Tarjan<'a> {
        net: &'a Netlist,
        index: Vec<usize>,
        low: Vec<usize>,
        stack: Vec<usize>,
        on: Vec<bool>,
        next: usize,
        out: Vec<Vec<usize>>,
    }
    fn go(t: &mut Tarjan, v: usize) {
        t.next += 1;
        (t.index[v], t.low[v], t.on[v]) = (t.next, t.next, true);
        t.stack.push(v);
        for f in &t.net.nodes[v].fanins {
            if t.net.is_input(f.sig) {
                continue;
            }
            if t.index[f.sig] == 0 {
                go(t, f.sig);
                t.low[v] = t.low[v].min(t.low[f.sig]);
            } else if t.on[f.sig] {
                t.low[v] = t.low[v].min(t.index[f.sig]);
            }
        }
        if t.low[v] == t.index[v] {
            let at = t.stack.iter().position(|&x| x == v).unwrap();
            let group = t.stack.split_off(at);
            group.iter().for_each(|&x| t.on[x] = false);
            t.out.push(group);
        }
    }
    let n = net.nodes.len();
    let mut t = Tarjan { net, index: vec![0; n], low: vec![0; n], stack: vec![], on: vec![false; n], next: 0, out: vec![] };
    for v in 0..n {
        if t.index[v] == 0 {
            go(&mut t, v);
        }
    }
    t.out
}

pub fn is_loop(net: &Netlist, group: &[usize]) -> bool {
    group.len() > 1 || net.nodes[group[0]].fanins.iter().any(|f| f.sig == group[0])
}

/// Find a past that lets nodes run up to `depth` clocks late.
pub fn solve(net: &Netlist, depth: usize) -> History {
    let v = net.nodes.len();
    let len = depth + net.max_age() + 2;
    let groups = loops(net);

    // Nodes that no loop depends on
    let mut forward = vec![true; v];
    let mut todo: Vec<usize> = groups.iter().filter(|g| is_loop(net, g)).flatten().copied().collect();
    while let Some(n) = todo.pop() {
        if std::mem::replace(&mut forward[n], false) {
            todo.extend(net.nodes[n].fanins.iter().filter(|f| !net.is_input(f.sig)).map(|f| f.sig));
        }
    }
    // ... and that see an input which hardly ever changes, whose value is unknown: do not ask for a past
    let mut skip = vec![false; v];
    for n in groups.iter().flatten().copied() {
        skip[n] = forward[n]
            && net.nodes[n]
                .fanins
                .iter()
                .any(|f| if net.is_input(f.sig) { net.inputs[f.sig - v].is_static } else { skip[f.sig] });
    }

    let mut s = BasicSolver::default();
    let vars: Vec<Vec<Lit>> =
        (0..net.n_signals()).map(|_| (0..len).map(|_| Lit::new(s.new_var_default(), true)).collect()).collect();
    for (sig, init) in net.init.iter().enumerate() {
        for (k, value) in init.iter().enumerate() {
            if let Some(b) = value {
                s.add_clause_reuse(&mut vec![if *b { vars[sig][k] } else { !vars[sig][k] }]);
            }
        }
    }
    let mut limit = vec![depth; v];
    let mut assume: Vec<Lit> = vec![];
    for g in &groups {
        if g.iter().all(|&n| skip[n]) {
            continue;
        }
        // One switch per clock into the past
        let on: Vec<Lit> = (0..depth).map(|_| Lit::new(s.new_var_default(), true)).collect();
        for (k, &on) in on.iter().enumerate() {
            for &n in g {
                let node = &net.nodes[n];
                for idx in 0..1u16 << node.fanins.len() {
                    let mut clause = vec![!on];
                    for (b, f) in node.fanins.iter().enumerate() {
                        let x = vars[f.sig][k + f.age];
                        clause.push(if idx >> b & 1 == 1 { !x } else { x });
                    }
                    clause.push(if node.lut >> idx & 1 == 1 { vars[n][k] } else { !vars[n][k] });
                    s.add_clause_reuse(&mut clause);
                }
            }
        }
        // Deepest past that still works: all of it, or as far as it goes
        let mut ok = |to: usize, assume: &[Lit]| s.solve_limited(&[assume, &on[..to]].concat()) == lbool::TRUE;
        let mut deep = depth;
        if !ok(deep, &assume) {
            let mut bad = depth;
            deep = 0;
            while deep + 1 < bad {
                let mid = (deep + bad) / 2;
                if ok(mid, &assume) { deep = mid } else { bad = mid }
            }
        }
        g.iter().for_each(|&n| limit[n] = deep);
        assume.extend(&on[..deep]);
    }
    let sat = s.solve_limited(&assume) == lbool::TRUE;
    debug_assert!(sat);
    let value = vars.iter().map(|sig| sig.iter().map(|&x| s.value_lit(x) == lbool::TRUE).collect()).collect();
    History { value, limit, forward }
}

/// True if some loop is too short to go all the way round the chain of CLBs, and is more than one CLB feeding itself.
pub fn needs_feedback(net: &Netlist, ring: usize) -> Option<(Tap, Tap)> {
    let v = net.nodes.len();
    let far = usize::MAX / 4;
    let mut dist = vec![vec![far; v]; v]; // dist[a][b]: least clocks from a to b
    for (b, node) in net.nodes.iter().enumerate() {
        for f in node.fanins.iter().filter(|f| !net.is_input(f.sig)) {
            if f.sig == b && (2..ring).contains(&f.age) {
                return Some((*f, Tap { sig: b, age: 0 }));
            }
            dist[f.sig][b] = dist[f.sig][b].min(f.age);
        }
    }
    for k in 0..v {
        for a in 0..v {
            for b in 0..v {
                dist[a][b] = dist[a][b].min(dist[a][k] + dist[k][b]);
            }
        }
    }
    for a in 0..v {
        for b in 0..a {
            if dist[a][b] + dist[b][a] < ring {
                return Some((Tap { sig: a, age: 0 }, Tap { sig: b, age: 0 }));
            }
        }
    }
    None
}
