// Placement of standard cells in rows by simulated annealing. Run by place.py.
//
// Every state is legal: cells lie on sites, in rows, without overlaps. The cost is the half-perimeter wire length of all
// nets in um, plus a penalty for bins that are fuller than FULL, which leaves the router room everywhere.
//
// Pads are the pins of a macro: vertical lines or lanes over its whole height, one or more Metal4 tracks wide. They are
// placed along with the cells, on tracks of their own, and cost no vertical wire.
//
// stdin:  seconds seed hot, rows sites site_um row_um full bin_rows bin_sites, 1 if the first row is upside down
//         cells, for each: width in sites, row and site or -1 -1, mirrored
//         pads, for each: tracks, first track or -1; then number of tracks that pads may not use, and these
//         nets, for each: weight, number of pins, for each pin: cell, cells + pad or -1, x and y in um (from the cell's
//         lower left corner in orientation N, or on the tile)
// stdout: cost, wire length, then for each cell: row, site, mirrored, then for each pad: first track
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <vector>
using namespace std;

struct Pin { int cell; float x, y; };
struct Net { float weight; vector<Pin> pins; float cost; };
struct Cell { int w, row, x; bool m; vector<int> nets; };

static uint64_t rs;
static uint32_t rnd() { rs ^= rs << 13; rs ^= rs >> 7; rs ^= rs << 17; return uint32_t(rs * 0x2545F4914F6CDD1DULL >> 32); }
static int below(int n) { return int(uint64_t(rnd()) * n >> 32); }
static float unit() { return rnd() * 2.3283064e-10f; }

static int R, S, BR, BS, nbx, flip0, nc, np;
static float SITE, ROWH, FULL;
static const float CROWD = 0.6f;  // um per site^2 above FULL
static vector<Cell> C;
static vector<Net> N;
static vector<int> occ;    // cell on each site, or -1
static vector<int> used;   // sites used in each bin
static vector<int> track;  // pad on each track, -1 or -2 if not allowed
struct Pad { int w, x; vector<int> nets; };
static vector<Pad> P;

static float net_cost(const Net& n) {
    float x0 = 1e9, x1 = -1e9, y0 = 1e9, y1 = -1e9;
    for (auto& p : n.pins) {
        float x = p.x, y = p.y;
        if (p.cell >= nc) {
            const Pad& a = P[p.cell - nc];
            x = (a.x + (a.w - 1) * 0.5f) * SITE;
            x0 = min(x0, x); x1 = max(x1, x);
            continue;
        }
        if (p.cell >= 0) {
            const Cell& c = C[p.cell];
            x = (c.m ? c.w * SITE - p.x : p.x) + c.x * SITE;
            y = ((c.row + flip0) & 1 ? ROWH - p.y : p.y) + c.row * ROWH;  // odd rows are upside down
        }
        x0 = min(x0, x); x1 = max(x1, x); y0 = min(y0, y); y1 = max(y1, y);
    }
    return n.weight * (x1 - x0 + max(0.f, y1 - y0));
}

static float crowd(int b) { float o = used[b] - FULL * BR * BS; return o > 0 ? CROWD * o * o : 0; }

struct Move { int cell, row, x; bool m; };
static vector<Move> old_, new_;
static vector<int> touched, bins;
static vector<uint32_t> nstamp, bstamp;
static uint32_t stamp = 0;
static vector<float> before;

static void bin_add(int row, int x, int w, int sign) {
    for (int i = x; i < x + w; i++) {
        int b = row / BR * nbx + i / BS;
        if (bstamp[b] != stamp) bstamp[b] = stamp, bins.push_back(b);
        used[b] += sign;
    }
}
static float bin_cost_before(const vector<Move>& a, const vector<Move>& b) {
    float s = 0;
    bins.clear();
    for (auto* l : {&a, &b}) for (auto& m : *l) for (int i = m.x; i < m.x + C[m.cell].w; i++) {
        int k = m.row / BR * nbx + i / BS;
        if (bstamp[k] != stamp) bstamp[k] = stamp, bins.push_back(k), s += crowd(k);
    }
    return s;
}
static void put(const vector<Move>& l) {
    for (auto& m : l) {
        Cell& c = C[m.cell];
        c.row = m.row; c.x = m.x; c.m = m.m;
        fill_n(occ.begin() + m.row * S + m.x, c.w, m.cell);
    }
}
static void lift(const vector<Move>& l) { for (auto& m : l) fill_n(occ.begin() + m.row * S + m.x, C[m.cell].w, -1); }

// Try to go from old_ to new_, both for the same cells
static bool attempt(float t) {
    stamp++;
    float d = -bin_cost_before(old_, new_);
    touched.clear();
    for (auto& m : old_) for (int n : C[m.cell].nets) if (nstamp[n] != stamp) nstamp[n] = stamp, touched.push_back(n);
    lift(old_); put(new_);
    for (auto& m : old_) for (int i = m.x; i < m.x + C[m.cell].w; i++) used[m.row / BR * nbx + i / BS]--;
    for (auto& m : new_) for (int i = m.x; i < m.x + C[m.cell].w; i++) used[m.row / BR * nbx + i / BS]++;
    for (int b : bins) d += crowd(b);
    before.resize(touched.size());
    for (size_t i = 0; i < touched.size(); i++) {
        Net& n = N[touched[i]];
        before[i] = n.cost;
        n.cost = net_cost(n);
        d += n.cost - before[i];
    }
    if (d <= 0 || unit() < exp(-d / t)) return true;
    for (size_t i = 0; i < touched.size(); i++) N[touched[i]].cost = before[i];
    lift(new_); put(old_);
    for (auto& m : new_) for (int i = m.x; i < m.x + C[m.cell].w; i++) used[m.row / BR * nbx + i / BS]--;
    for (auto& m : old_) for (int i = m.x; i < m.x + C[m.cell].w; i++) used[m.row / BR * nbx + i / BS]++;
    return false;
}

static Move now(int c) { return {c, C[c].row, C[c].x, C[c].m}; }

// Free sites around [x, x + w) in a row, up to the next cells
static void gap(int row, int x, int w, int& lo, int& hi) {
    const int* o = &occ[row * S];
    lo = x; hi = x + w;
    while (lo > 0 && o[lo - 1] < 0) lo--;
    while (hi < S && o[hi] < 0) hi++;
}

// Move cell c to about (row, x); the cells there go to where c was
static bool trade(int c, int row, int x, float t) {
    int w = C[c].w;
    x = max(0, min(S - w, x));
    old_.clear(); new_.clear();
    int last = -1, sum = 0;
    for (int i = x; i < x + w; i++) {
        int k = occ[row * S + i];
        if (k == c) return false;
        if (k >= 0 && k != last) old_.push_back(now(k)), sum += C[k].w, last = k;
    }
    int lo, hi;
    if (old_.empty()) {
        gap(row, x, w, lo, hi);
    } else {
        // Room for c: from the first to the last cell that makes way, and the free sites next to them
        int a = old_.front().x, b = old_.back().x + C[old_.back().cell].w;
        gap(row, a, b - a, lo, hi);
    }
    if (hi - lo < w) return false;
    int nx = max(lo, min(hi - w, x));
    int l2, h2;
    gap(C[c].row, C[c].x, w, l2, h2);
    if (C[c].row == row && l2 < hi && lo < h2) return false;  // neighbours: see swap2
    if (h2 - l2 < sum) return false;
    int at = l2 + below(h2 - l2 - sum + 1);
    if (rnd() & 1) at = max(l2, min(h2 - sum, C[c].x));
    for (auto& m : old_) {
        new_.push_back({m.cell, C[c].row, at, bool(m.m ^ (below(4) == 0))});
        at += C[m.cell].w;
    }
    old_.push_back(now(c));
    new_.push_back({c, row, nx, bool(C[c].m ^ (below(4) == 0))});
    return attempt(t);
}

// Swap a cell with the next one in its row
static bool swap2(int c, float t) {
    int row = C[c].row, lo, hi, i = C[c].x + C[c].w;
    while (i < S && occ[row * S + i] < 0) i++;
    if (i == S) return false;
    int d = occ[row * S + i];
    gap(row, C[c].x, C[d].x + C[d].w - C[c].x, lo, hi);
    int spare = hi - lo - C[c].w - C[d].w, a = below(spare + 1), b = below(spare - a + 1);
    old_ = {now(c), now(d)};
    new_ = {{d, row, lo + a, C[d].m}, {c, row, lo + a + C[d].w + b, C[c].m}};
    return attempt(t);
}

// Shift or mirror a cell where it is
static bool nudge(int c, float t) {
    int lo, hi;
    gap(C[c].row, C[c].x, C[c].w, lo, hi);
    old_ = {now(c)};
    new_ = {{c, C[c].row, lo + below(hi - lo - C[c].w + 1), bool(rnd() & 1)}};
    return attempt(t);
}

// Move a pad, or let it trade places with another one that is as wide
static bool move_pad(int a, float t, float range) {
    Pad& p = P[a];
    int b = -1, at;
    if (rnd() & 1) {
        b = below(np);
        if (b == a || P[b].w != p.w) return false;
        at = P[b].x;
    } else {
        at = p.x + below(2 * int(range) + 1) - int(range);
        if (at < 0 || at + p.w > S) return false;
        for (int i = at; i < at + p.w; i++) if (track[i] != -1 && track[i] != a) return false;
    }
    int was = p.x;
    stamp++; touched.clear();
    for (int k : {a, b}) if (k >= 0) for (int n : P[k].nets) if (nstamp[n] != stamp) nstamp[n] = stamp, touched.push_back(n);
    auto go = [&](int xa, int xb) {
        fill_n(track.begin() + p.x, p.w, -1);
        if (b >= 0) P[b].x = xb, fill_n(track.begin() + xb, p.w, b);
        p.x = xa; fill_n(track.begin() + xa, p.w, a);
    };
    go(at, was);
    float d = 0;
    before.resize(touched.size());
    for (size_t i = 0; i < touched.size(); i++) {
        Net& n = N[touched[i]];
        before[i] = n.cost; n.cost = net_cost(n); d += n.cost - before[i];
    }
    if (d <= 0 || unit() < exp(-d / t)) return true;
    for (size_t i = 0; i < touched.size(); i++) N[touched[i]].cost = before[i];
    go(was, at);
    return false;
}

int main() {
    double seconds; int seed, nn; float hot;
    if (scanf("%lf %d %f %d %d %f %f %f %d %d %d %d", &seconds, &seed, &hot, &R, &S, &SITE, &ROWH, &FULL, &BR, &BS, &flip0, &nc) != 12) return 1;
    rs = 0x9E3779B97F4A7C15ULL * (2 * seed + 1);
    for (int i = 0; i < 9; i++) rnd();
    C.resize(nc); occ.assign(R * S, -1);
    nbx = (S + BS - 1) / BS;
    used.assign((R + BR - 1) / BR * nbx, 0); bstamp.assign(used.size(), 0);
    vector<int> todo;
    for (int i = 0; i < nc; i++) {
        int m; Cell& c = C[i];
        if (scanf("%d %d %d %d", &c.w, &c.row, &c.x, &m) != 4) return 1;
        c.m = m;
        if (c.row < 0) todo.push_back(i); else fill_n(occ.begin() + c.row * S + c.x, c.w, i);
    }
    if (scanf("%d", &np) != 1) return 1;
    P.resize(np); track.assign(S, -1);
    for (auto& p : P) if (scanf("%d %d", &p.w, &p.x) != 2) return 1;
    int nb;
    if (scanf("%d", &nb) != 1) return 1;
    for (int i = 0, k; i < nb; i++) { if (scanf("%d", &k) != 1) return 1; track[k] = -2; }
    for (int i = 0; i < np; i++) if (P[i].x >= 0) fill_n(track.begin() + P[i].x, P[i].w, i);
    for (int i = 0; i < np; i++) for (int tries = 0; P[i].x < 0; tries++) {
        int x = below(S - P[i].w + 1); bool ok = true;
        for (int k = x; k < x + P[i].w; k++) ok &= track[k] == -1;
        if (ok) P[i].x = x, fill_n(track.begin() + x, P[i].w, i);
        else if (tries > 1000000) return 3;
    }
    // From scratch: at random, the rows evenly filled
    for (size_t i = todo.size(); i > 1; i--) swap(todo[i - 1], todo[below(i)]);
    vector<int> fill(R, 0);
    for (int i : todo) {
        int r = min_element(fill.begin(), fill.end()) - fill.begin();
        if (fill[r] + C[i].w > S) return 2;
        C[i].row = r; C[i].x = fill[r]; fill[r] += C[i].w;
        fill_n(occ.begin() + r * S + C[i].x, C[i].w, i);
    }
    for (auto& c : C) bin_add(c.row, c.x, c.w, 1);
    if (scanf("%d", &nn) != 1) return 1;
    N.resize(nn); nstamp.assign(nn, 0);
    for (int i = 0; i < nn; i++) {
        int k;
        if (scanf("%f %d", &N[i].weight, &k) != 2) return 1;
        N[i].pins.resize(k);
        for (auto& p : N[i].pins) {
            if (scanf("%d %f %f", &p.cell, &p.x, &p.y) != 3) return 1;
            if (p.cell < 0) continue;
            auto& l = p.cell >= nc ? P[p.cell - nc].nets : C[p.cell].nets;
            if (l.empty() || l.back() != i) l.push_back(i);
        }
        N[i].cost = net_cost(N[i]);
    }

    auto start = chrono::steady_clock::now();
    const float cold = 0.08f;
    float t = hot, range = hot > 10 ? S : 40;
    long tried = 0, taken = 0;
    for (long i = 0;; i++) {
        if (i % 4096 == 0) {
            double f = chrono::duration<double>(chrono::steady_clock::now() - start).count() / seconds;
            if (f >= 1) break;
            t = f < 0.93 ? hot * pow(cold / hot, f / 0.93) : 0.005f;
            if (tried > 100000) {
                // About 44 % of the moves should be accepted
                range = max(6.f, min(float(S), range * (0.56f + float(taken) / tried)));
                tried = taken = 0;
            }
        }
        if (np && below(12) == 0) { move_pad(below(np), t, range); continue; }
        int c = below(nc), k = below(16);
        if (k < 3) { swap2(c, t); continue; }
        if (k < 5) { nudge(c, t); continue; }
        float x = C[c].x, y = C[c].row;
        if (k < 8 && C[c].nets.size()) {
            // To another pin of one of its nets
            const Net& n = N[C[c].nets[below(C[c].nets.size())]];
            const Pin& p = n.pins[below(n.pins.size())];
            if (p.cell >= nc) x = P[p.cell - nc].x; else if (p.cell >= 0) x = C[p.cell].x, y = C[p.cell].row; else x = p.x / SITE, y = p.y / ROWH;
        }
        float ry = max(1.5f, range * SITE / ROWH);
        int nx = lround(x + (2 * unit() - 1) * range), ny = lround(y + (2 * unit() - 1) * ry);
        if (ny < 0 || ny >= R) continue;
        tried++;
        taken += trade(c, ny, nx, t);
    }
    double wire = 0, extra = 0;
    for (auto& n : N) wire += net_cost(n) / n.weight;
    for (size_t b = 0; b < used.size(); b++) extra += crowd(b);
    double cost = extra;
    for (auto& n : N) cost += net_cost(n);
    printf("%.1f %.1f\n", cost, wire);
    for (auto& c : C) printf("%d %d %d\n", c.row, c.x, int(c.m));
    for (auto& p : P) printf("%d\n", p.x);
}
